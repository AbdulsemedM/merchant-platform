import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../db/app_database.dart';

// The synced entities (slice 2 spec §8). The account of every change is a
// business (ADR 0001), so each adapter writes the rows of the business the
// change says it belongs to, never "the selected business", which can change
// while a sync runs.

/// Entity names, as the server's feed and synclane know them.
abstract final class SyncedEntity {
  static const business = 'business';
  static const locations = 'locations';
}

/// The registry, in pull order: the business row first, then its locations.
SyncEntityRegistry syncEntities(AppDatabase db) => SyncEntityRegistry([
  SyncEntity(
    name: SyncedEntity.business,
    // Pull only: business settings are still changed online (slice 2 spec §2).
    endpoint: const RestEndpoint(create: '/'),
    serverIdFrom: null,
    pull: const PullEndpoint('/sync/business/changes'),
    adapter: BusinessAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.locations,
    endpoint: const RestEndpoint(create: '/locations', update: '/locations/{id}'),
    // The phone makes each location's id (UUIDv7); the server keeps it.
    serverIdFrom: null,
    // The server's version wins, and the person is told (slice 2 spec §3.4).
    conflictResolver: ConflictStrategy.serverWins.resolver(),
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/locations/changes'),
    adapter: LocationsAdapter(db),
  ),
]);

/// The server's state of a location in an answer. A `412 version_conflict`
/// carries it in `details.current` (`{ code, message, details: { current } }`);
/// a successful write returns the location, with its version in `ETag`.
/// synclane reads both: to settle a conflict, and to move later changes of
/// the same location to the version a write returned.
RemoteState remoteStateFromApi(SyncResponse response) => switch (response.body) {
  {'details': {'current': final Map<String, Object?> current}} => (
    data: current,
    version: switch (current['version']) {
      final int v => '$v',
      _ => null,
    },
  ),
  _ => remoteStateFromBody(response),
};

/// A version from an `ETag` (`"3"`, `W/"3"`) or a feed row (`3`).
int? parseVersion(String? raw) =>
    raw == null ? null : int.tryParse(raw.replaceFirst('W/', '').replaceAll('"', '').trim());

Future<bool> _hasBusiness(AppDatabase db, String businessId) async =>
    await (db.select(db.cachedBusinesses)..where((b) => b.id.equals(businessId))).getSingleOrNull() != null;

/// Writes pulled locations into `cached_locations`.
class LocationsAdapter extends SyncEntityAdapter {
  const LocationsAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    if (changes.isEmpty) return;
    final businessId = changes.first.accountId!;
    // Nobody on this phone belongs to it any more: nothing to keep.
    if (!await _hasBusiness(_db, businessId)) return;
    for (final change in changes) {
      final row = _db.cachedLocations;
      switch (change.type) {
        case RemoteChangeType.delete:
          await (_db.delete(row)..where((l) => l.id.equals(change.entityId) & l.businessId.equals(businessId))).go();
        case RemoteChangeType.upsert when change.hasPendingLocalChanges:
          // A change made here is on its way. Its answer, or the conflict
          // rule, settles the row; until then the person sees their own edit.
          await (_db.update(row)..where((l) => l.id.equals(change.entityId))).write(
            const CachedLocationsCompanion(stale: Value(false)),
          );
        case RemoteChangeType.upsert:
          await _upsert(businessId, change.entityId, change.data!);
      }
    }
  }

  Future<void> _upsert(String businessId, String id, Map<String, Object?> data) async {
    final existing = await (_db.select(_db.cachedLocations)..where((l) => l.id.equals(id))).getSingleOrNull();
    final values = CachedLocationsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      kind: Value(data['kind']! as String),
      name: Value(data['name']! as String),
      code: Value(data['code']! as String),
      canSell: Value(data['canSell']! as bool),
      active: Value(data['active']! as bool),
      version: Value(data['version']! as int),
      stale: const Value(false),
    );
    if (existing != null) {
      await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(id))).write(values);
    } else {
      await _db.into(_db.cachedLocations).insert(values.copyWith(position: Value(await nextPosition(_db, businessId))));
    }
  }

  /// The server accepted a change made here: store its version, and for a
  /// new location the code the server chose if the person left it empty.
  /// The other fields already show what the person did; a later change of
  /// theirs may still be on its way, and the next pull brings the rest.
  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final data = acknowledgement.data;
    final version = switch (data?['version']) {
      final int v => v,
      _ => parseVersion(acknowledgement.serverVersion),
    };
    if (version == null) return;
    final id = acknowledgement.entityId;
    await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(id))).write(
      CachedLocationsCompanion(version: Value(version)),
    );
    if (data?['code'] case final String code) {
      await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(id) & l.code.equals(''))).write(
        CachedLocationsCompanion(code: Value(code)),
      );
    }
  }

  /// The locations the phone may see changed: everything from the server
  /// is sent again. Rows it doesn't send are deleted at the end, except
  /// locations added here and not sent yet (version 0).
  @override
  Future<void> prepareFullResyncFor(String accountId) =>
      (_db.update(_db.cachedLocations)..where((l) => l.businessId.equals(accountId) & l.version.isBiggerThanValue(0))).write(
        const CachedLocationsCompanion(stale: Value(true)),
      );

  @override
  Future<void> completeFullResyncFor(String accountId) =>
      (_db.delete(_db.cachedLocations)..where((l) => l.businessId.equals(accountId) & l.stale.equals(true))).go();
}

/// The position after the last of [businessId]'s locations.
Future<int> nextPosition(AppDatabase db, String businessId) async {
  final last = db.cachedLocations.position.max();
  final max = await (db.selectOnly(db.cachedLocations)
        ..addColumns([last])
        ..where(db.cachedLocations.businessId.equals(businessId)))
      .map((r) => r.read(last))
      .getSingle();
  return (max ?? -1) + 1;
}

/// Writes the pulled business row: its name and phone in `cached_businesses`,
/// its lock time in everyone's cached access.
class BusinessAdapter extends SyncEntityAdapter {
  const BusinessAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    for (final change in changes) {
      final data = change.data;
      if (change.type != RemoteChangeType.upsert || data == null) continue;
      final id = change.entityId;
      await (_db.update(_db.cachedBusinesses)..where((b) => b.id.equals(id))).write(
        CachedBusinessesCompanion(name: Value(data['name']! as String), phone: Value(data['phone'] as String?)),
      );
      if (data['lockAfterMinutes'] case final int minutes) {
        await (_db.update(_db.cachedAccess)..where((a) => a.businessId.equals(id))).write(
          CachedAccessCompanion(lockAfterMinutes: Value(minutes)),
        );
      }
    }
  }
}
