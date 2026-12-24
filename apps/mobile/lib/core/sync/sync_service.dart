import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:synclane/synclane.dart';
import 'package:synclane_drift/synclane_drift.dart';
import 'package:synclane_flutter/synclane_flutter.dart';

import '../customers/customers.dart';
import '../db/app_database.dart';
import '../sales/sales.dart';
import 'business_transport.dart';
import 'catalog_writes.dart';
import 'classifier.dart';
import 'customer_writes.dart';
import 'entities.dart';
import 'location_writes.dart';
import 'sale_writes.dart';
import 'stock_writes.dart';

/// synclane wired into the app (slice 2 spec §8): its tables in the app's
/// database, one queue per business on this phone, and sync while the app
/// is open (§4.10): the app's widget tree calls [start] and [stop].
class SyncService {
  SyncService({
    required AppDatabase db,
    required SyncTransport transport,
    required String? Function() activeBusiness,
    ConnectivitySource? connectivity,
    Duration? periodicInterval = const Duration(minutes: 5),
    Duration debounce = const Duration(milliseconds: 500),
  }) : storage = DriftSyncStorage(db),
       _transport = transport,
       _connectivity = connectivity,
       _periodicInterval = periodicInterval,
       _debounce = debounce {
    queue = OperationQueue(storage: storage);
    final entities = syncEntities(db);
    engine = SyncEngine(
      storage: storage,
      transport: BusinessTransport(transport),
      requestBuilder: RestRequestBuilder(entities: entities, storage: storage).build,
      activeAccount: activeBusiness,
      entities: entities,
      classifier: const ApiResponseClassifier(),
      // One at a time, in the order they were made: a later count must not
      // reach the ledger before an earlier adjustment of the same product.
      config: const SyncEngineConfig(maxConcurrentOperations: 1),
    );
    locations = LocationWrites(db, queue);
    catalog = CatalogWrites(db, queue);
    stock = StockWrites(db, queue);
    sales = SaleWrites(db, queue);
    customers = CustomerWrites(db, queue);
    _madeHere = SalesStore(db);
    _received = CustomerStore(db);
    ready = _initialize();
  }

  final DriftSyncStorage storage;
  final SyncTransport _transport;
  final ConnectivitySource? _connectivity;
  final Duration? _periodicInterval;
  final Duration _debounce;
  late final OperationQueue queue;
  late final SyncEngine engine;
  late final LocationWrites locations;
  late final CatalogWrites catalog;
  late final StockWrites stock;
  late final SaleWrites sales;
  late final CustomerWrites customers;
  late final SalesStore _madeHere;
  late final CustomerStore _received;

  /// Completes once the storage is ready: wait for it before queueing.
  late final Future<void> ready;

  final _asked = <String>{};
  SyncLaneFlutter? _lane;
  bool _wanted = false;
  bool _disposed = false;
  final _status = ValueNotifier(const SyncStatus());

  /// The sync status of the business that syncs.
  ValueListenable<SyncStatus> get status => _status;

  Future<void> _initialize() async {
    await storage.initialize();
    await engine.initialize();
    // This phone's sales and money received are kept 30 days; older ones are read online (D-023).
    final before = DateTime.now().subtract(const Duration(days: 30));
    await _madeHere.forgetBefore(before);
    await _received.forgetBefore(before);
  }

  /// Starts syncing on its own: now, on resume, when the network returns,
  /// when a retry is due and every [periodicInterval].
  Future<void> start() async {
    _wanted = true;
    await ready;
    if (!_wanted || _disposed || _lane != null) return;
    final lane = _lane = SyncLaneFlutter(
      engine: engine,
      queue: queue,
      connectivity: _connectivity,
      periodicInterval: _periodicInterval,
      debounce: _debounce,
    );
    void mirror() => _status.value = lane.status.value;
    lane.status.addListener(mirror);
    lane.start();
    mirror();
  }

  /// Stops the triggers (the app's widgets are gone). Queued work stays.
  Future<void> stop() async {
    _wanted = false;
    final lane = _lane;
    _lane = null;
    await lane?.dispose();
  }

  /// Syncs now, sending at once what waited for the network (the person
  /// asked). Failures are already recorded in the status.
  Future<void> syncNow() async {
    await ready;
    if (_disposed) return;
    try {
      if (_lane case final lane?) {
        await lane.syncNow();
      } else {
        await engine.syncNow(retryNow: true);
      }
    } on Object {
      // In status.lastError.
    }
  }

  /// Operations of [businessId] not sent yet, failed ones included.
  Future<int> unsent(String businessId) async {
    await ready;
    final counts = await storage.countOperations(accountId: businessId);
    return counts.entries
        .where((e) => e.key != SyncOperationStatus.acknowledged && e.key != SyncOperationStatus.cancelled)
        .fold<int>(0, (sum, e) => sum + e.value);
  }

  /// [businessId]'s changes not sent yet, newest first.
  Future<List<SyncOperation>> waiting(String businessId) async {
    await ready;
    return storage.listOperations(
      accountId: businessId,
      limit: 200,
      statuses: {
        SyncOperationStatus.pending,
        SyncOperationStatus.leased,
        SyncOperationStatus.sending,
        SyncOperationStatus.retryScheduled,
        SyncOperationStatus.rejected,
        SyncOperationStatus.conflict,
      },
    );
  }

  /// Sends a failed change again (and what waited on it).
  Future<void> retry(String operationId) async {
    await queue.retry(operationId);
    unawaited(syncNow());
  }

  /// The server's version that [operationId]'s change ran into, while the
  /// person hasn't chosen (slice 6 spec §3.7).
  Future<SyncConflict?> conflict(String operationId) => storage.getConflict(operationId);

  /// Settles a change of a customer the person was asked about: sends
  /// theirs, or keeps the other person's version of the details both changed.
  Future<void> settle(SyncOperation operation, {required bool keepMine}) async {
    _asked.add(operation.id);
    await storage.runInTransaction(() async {
      final conflict = await storage.getConflict(operation.id);
      if (conflict == null) return; // Settled by a tap just before.
      final left = keepMine ? null : await customers.keepTheirs(operation, conflict);
      await engine.resolveConflict(operation.id, switch (left) {
        _ when keepMine => const UseLocal(),
        final payload? => MergeResolution(payload),
        null => const UseRemote(),
      });
    });
    unawaited(syncNow());
  }

  /// Whether the person chose how to settle [operationId], and needn't be told.
  bool wasAsked(String operationId) => _asked.contains(operationId);

  /// Drops a change that was not sent, and undoes it on the phone. Dropping
  /// a new record drops the later changes to it too, a sale the returns from
  /// it, and a customer their sales, payments and corrections: they have
  /// nothing to change.
  Future<void> discard(SyncOperation operation) => storage.runInTransaction(() async {
    final dropped = [operation];
    // Oldest first, so that a sale to a dropped customer is dropped before its return.
    for (final later in (await waiting(operation.accountId)).reversed) {
      if (later.id == operation.id) continue;
      final creates = dropped.where((d) => d.operationType == SyncOperationType.create);
      if (creates.any((c) => later.entityName == c.entityName && later.entityId == c.entityId)) {
        if (!later.status.isInFlight) await queue.cancel(later.id);
      } else if (creates.any((c) => _needs(later, c))) {
        await queue.cancel(later.id);
        await _undo(later);
        dropped.add(later);
      }
    }
    await queue.cancel(operation.id);
    await _undo(operation);
  });

  /// Whether [later] can't be recorded without the record [created] makes.
  static bool _needs(SyncOperation later, SyncOperation created) => switch ((created.entityName, later.entityName)) {
    (SyncedEntity.sales, SyncedEntity.saleReturns) => later.payload['saleId'] == created.entityId,
    (SyncedEntity.customers, SyncedEntity.customerPayments || SyncedEntity.customerEntries || SyncedEntity.sales) =>
      later.payload['customerId'] == created.entityId,
    _ => false,
  };

  Future<void> _undo(SyncOperation operation) async {
    await locations.undo(operation);
    await catalog.undo(operation);
    await stock.undo(operation);
    await sales.undo(operation);
    await customers.undo(operation);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stop();
    await ready.catchError((Object _) {});
    await engine.close();
    await _transport.close();
  }
}
