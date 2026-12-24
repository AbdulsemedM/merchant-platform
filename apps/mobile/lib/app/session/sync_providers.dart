import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synclane/synclane.dart';
import 'package:synclane_dio/synclane_dio.dart';
import 'package:synclane_flutter/synclane_flutter.dart';

import '../../core/api/api_client.dart';
import '../../core/catalog/catalog.dart';
import '../../core/db/app_database.dart';
import '../../core/sync/carrier.dart';
import '../../core/sync/classifier.dart';
import '../../core/sync/entities.dart';
import '../../core/sync/sync_service.dart';
import '../localization/app_settings.dart';
import 'session_providers.dart';

/// How sync requests reach the API: Dio, signed by the carrier (slice 2 spec
/// §4.1). Tests replace it with a fake server.
final syncTransportProvider = Provider<SyncTransport>((ref) {
  final carrier = SyncCarrier(
    api: ref.read(apiClientProvider),
    cache: ref.read(identityCacheProvider),
    activeUserId: () => ref.read(accountsProvider).activeUserId,
  );
  return DioSyncTransport(
    dio: Dio(BaseOptions(baseUrl: apiBaseUrl, connectTimeout: const Duration(seconds: 15))),
    authentication: SyncAuthentication(accessToken: carrier.accessToken, refresh: carrier.refresh),
    defaultTimeout: const Duration(seconds: 30),
    closeDio: true,
  );
});

/// Whether the phone has a network: a hint that starts a sync when it comes back.
final connectivityProvider = Provider<ConnectivitySource?>(
  (ref) => StreamConnectivitySource(
    Connectivity().onConnectivityChanged.map((results) => !results.contains(ConnectivityResult.none)),
  ),
);

/// The business whose changes sync: the one selected by the person using the
/// app, and while the app is locked the last one selected, so a locked shop
/// phone still sends its work (slice 2 spec §4.12). Remembered on the phone.
final syncBusinessProvider = NotifierProvider<SyncBusiness, String?>(SyncBusiness.new);

class SyncBusiness extends Notifier<String?> {
  static const _key = 'sync.business';

  @override
  String? build() {
    ref.listen(selectedBusinessProvider, (_, business) {
      if (business != null && business.id != state) _set(business.id);
    });
    return ref.read(selectedBusinessProvider)?.id ?? ref.read(sharedPreferencesProvider).getString(_key);
  }

  void _set(String? businessId) {
    state = businessId;
    final prefs = ref.read(sharedPreferencesProvider);
    unawaited(businessId == null ? prefs.remove(_key) : prefs.setString(_key, businessId));
  }

  /// The business left this phone.
  void forget(String businessId) {
    if (state == businessId) _set(null);
  }
}

/// When sync runs on its own (slice 2 spec §4.10).
@immutable
class SyncTiming {
  const SyncTiming({this.interval = const Duration(minutes: 5), this.debounce = const Duration(milliseconds: 500)});

  /// Between syncs while the app is open; null for never.
  final Duration? interval;

  /// Triggers this close together make one sync.
  final Duration debounce;
}

final syncTimingProvider = Provider<SyncTiming>((ref) => const SyncTiming());

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    db: ref.watch(appDatabaseProvider),
    transport: ref.watch(syncTransportProvider),
    activeBusiness: () => ref.read(syncBusinessProvider),
    connectivity: ref.watch(connectivityProvider),
    periodicInterval: ref.watch(syncTimingProvider).interval,
    debounce: ref.watch(syncTimingProvider).debounce,
  );
  ref.onDispose(service.dispose);

  // Someone signed in, or another business is selected: the paused business
  // may have a carrier again, and the new one should sync at once.
  void resume() {
    final business = ref.read(syncBusinessProvider);
    if (business == null) return;
    service.engine.resumeAuthentication(business);
    unawaited(service.syncNow());
  }

  ref.listen(syncBusinessProvider, (_, _) => resume());
  ref.listen(accountsProvider.select((a) => a.sessions.keys.toSet()), (before, after) {
    if (after.difference(before ?? const {}).isNotEmpty) resume();
  });

  final events = service.engine.events.listen((event) => _onEvent(ref, service, event));
  ref.onDispose(events.cancel);
  return service;
});

Future<void> _onEvent(Ref ref, SyncService service, SyncEvent event) async {
  switch (event) {
    // The server's version won (slice 2 spec §3.4, slice 3 §3.5): tell the person.
    case ConflictResolved(:final operation, resolution: UseRemote()) when !service.wasAsked(operation.id):
      final notice = await conflictNotice(ref.read(appDatabaseProvider), operation);
      if (notice != null) ref.read(syncNoticeProvider.notifier).show(notice);
    case OperationRejected(:final operation) when apiErrorCode(operation.lastError) == 'device_revoked':
      await removedFromBusiness(ref, operation.accountId);
    case PullFailed(:final accountId, :final error) when apiErrorCode(error) == 'device_revoked':
      await removedFromBusiness(ref, accountId);
    case RemoteChangesApplied(:final accountId, entityName: SyncedEntity.stockBalances, :final at):
      // The Stock screen says how fresh the balances are (slice 4 spec §4.10).
      await ref.read(sharedPreferencesProvider).setString(_stockPulledKey(accountId), at.toUtc().toIso8601String());
      ref.invalidate(stockPulledAtProvider(accountId));
    case RemoteChangesApplied(:final accountId, entityName: SyncedEntity.customerBalances, :final at):
      // As the Customers screen says of what they owe (slice 6 spec §8).
      await ref.read(sharedPreferencesProvider).setString(_customersPulledKey(accountId), at.toUtc().toIso8601String());
      ref.invalidate(customersPulledAtProvider(accountId));
    case RemoteChangesApplied(:final accountId, entityName: SyncedEntity.business, :final changes) when changes > 0:
      // Its details changed elsewhere: the app bar and receipts show the new ones.
      final selected = ref.read(selectedBusinessProvider);
      if (selected?.id != accountId) return;
      final cached = (await ref.read(identityCacheProvider).businesses(ref.read(accountsProvider).activeUserId ?? ''))
          .where((b) => b.id == accountId)
          .firstOrNull;
      if (cached != null && cached != selected) {
        await ref.read(selectedBusinessProvider.notifier).select(cached);
      }
      ref.invalidate(accessProvider);
    default:
  }
}

/// This phone was removed from [businessId] (slice 1 spec §4.10, slice 2
/// §4.14): the business, and every change waiting to be sent for it, are
/// deleted together. Other businesses' changes stay.
Future<void> removedFromBusiness(Ref ref, String businessId) async {
  final db = ref.read(appDatabaseProvider);
  final service = ref.read(syncServiceProvider);
  final name = (await (db.select(db.cachedBusinesses)..where((b) => b.id.equals(businessId))).getSingleOrNull())?.name;
  await service.ready;
  await db.transaction(() async {
    await service.engine.purgeAccount(businessId);
    await ref.read(identityCacheProvider).wipeBusiness(businessId);
  });
  ref.read(syncBusinessProvider.notifier).forget(businessId);
  if (ref.read(selectedBusinessProvider)?.id == businessId) {
    ref.read(businessNoticeProvider.notifier).show(name ?? '', 'device_revoked');
    await ref.read(selectedBusinessProvider.notifier).clear();
  }
}

String _stockPulledKey(String businessId) => 'stock.pulled.$businessId';

/// When [businessId]'s stock balances were last pulled, or null if never.
final stockPulledAtProvider = Provider.family<DateTime?, String>((ref, businessId) => _pulledAt(ref, _stockPulledKey(businessId)));

String _customersPulledKey(String businessId) => 'customers.pulled.$businessId';

/// When what [businessId]'s customers owe was last pulled, or null if never.
final customersPulledAtProvider = Provider.family<DateTime?, String>((ref, businessId) => _pulledAt(ref, _customersPulledKey(businessId)));

DateTime? _pulledAt(Ref ref, String key) {
  final raw = ref.read(sharedPreferencesProvider).getString(key);
  return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
}

/// The sync state of the business that syncs, for Home and the sync screen.
final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncStatus>(SyncStatusNotifier.new);

class SyncStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    final status = ref.watch(syncServiceProvider).status;
    void update() => state = status.value;
    status.addListener(update);
    ref.onDispose(() => status.removeListener(update));
    return status.value;
  }
}

/// Bumped whenever a queue may have changed (a change queued, sent,
/// retried, discarded or wiped), so counts and lists read it again.
final syncRevisionProvider = NotifierProvider<SyncRevision, int>(SyncRevision.new);

class SyncRevision extends Notifier<int> {
  @override
  int build() {
    final service = ref.watch(syncServiceProvider);
    final subscriptions = [
      service.queue.changes.listen((_) => state++),
      service.engine.purgedAccounts.listen((_) => state++),
      service.engine.events.listen((e) {
        if (e is SyncRunCompleted || e is OperationAcknowledged || e is OperationRejected || e is ConflictResolved) state++;
      }),
    ];
    ref.onDispose(() {
      for (final s in subscriptions) {
        unawaited(s.cancel());
      }
    });
    return 0;
  }
}

/// Changes made on this phone for [businessId] and not sent yet (the switcher, warnings).
final unsentCountProvider = FutureProvider.family<int, String>((ref, businessId) {
  ref.watch(syncRevisionProvider);
  return ref.read(syncServiceProvider).unsent(businessId);
});

/// The changes the sync screen lists for [businessId], newest first.
final waitingOperationsProvider = FutureProvider.family<List<SyncOperation>, String>((ref, businessId) {
  ref.watch(syncRevisionProvider);
  return ref.read(syncServiceProvider).waiting(businessId);
});

/// Something sync did that the person should hear about: a change of theirs
/// that another phone's change replaced.
@immutable
class SyncNotice {
  /// A location, product, category or customer; for a price level, [level] names it.
  const SyncNotice.conflict(this.name, {this.level}) : unit = null;

  /// A price: [name] is its product's.
  const SyncNotice.priceConflict(this.name, {required ProductUnit this.unit, required PriceLevel this.level});

  /// The location, product, category, price level or customer whose change was not saved.
  final String name;
  final ProductUnit? unit;
  final PriceLevel? level;
}

/// What to tell the person when the server's version replaced [operation].
Future<SyncNotice?> conflictNotice(AppDatabase db, SyncOperation operation) async {
  final id = operation.entityId;
  switch (operation.entityName) {
    case SyncedEntity.locations:
      final row = await (db.select(db.cachedLocations)..where((l) => l.id.equals(id))).getSingleOrNull();
      return SyncNotice.conflict(row?.name ?? '');
    case SyncedEntity.products:
      final row = await (db.select(db.cachedProducts)..where((p) => p.id.equals(id))).getSingleOrNull();
      return SyncNotice.conflict(row?.name ?? '');
    case SyncedEntity.categories:
      final row = await (db.select(db.cachedCategories)..where((c) => c.id.equals(id))).getSingleOrNull();
      return SyncNotice.conflict(row?.name ?? '');
    case SyncedEntity.priceLevels:
      final row = await (db.select(db.cachedPriceLevels)..where((l) => l.id.equals(id))).getSingleOrNull();
      return row == null
          ? null
          : SyncNotice.conflict(row.name ?? '', level: PriceLevel(id: row.id, key: row.levelKey, name: row.name, version: row.version));
    case SyncedEntity.customers:
      final row = await (db.select(db.cachedCustomers)..where((c) => c.id.equals(id))).getSingleOrNull();
      return SyncNotice.conflict(row?.name ?? '');
    case SyncedEntity.prices:
      final price = await (db.select(db.cachedPrices)..where((p) => p.id.equals(id))).getSingleOrNull();
      if (price == null) return null;
      final unit = await (db.select(db.cachedProductUnits)..where((u) => u.id.equals(price.productUnitId))).getSingleOrNull();
      final level = await (db.select(db.cachedPriceLevels)..where((l) => l.id.equals(price.priceLevelId))).getSingleOrNull();
      if (unit == null || level == null) return null;
      final product = await (db.select(db.cachedProducts)..where((p) => p.id.equals(unit.productId))).getSingleOrNull();
      return SyncNotice.priceConflict(
        product?.name ?? '',
        unit: ProductUnit(id: unit.id, key: unit.unitKey, name: unit.name, factorMilli: unit.factorMilli, isBase: unit.isBase),
        level: PriceLevel(id: level.id, key: level.levelKey, name: level.name, version: level.version),
      );
    default:
      return null;
  }
}

final syncNoticeProvider = NotifierProvider<SyncNoticeController, SyncNotice?>(SyncNoticeController.new);

class SyncNoticeController extends Notifier<SyncNotice?> {
  @override
  SyncNotice? build() => null;

  void show(SyncNotice notice) => state = notice;
  void dismiss() => state = null;
}
