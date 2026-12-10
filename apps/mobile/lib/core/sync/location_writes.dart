import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../api/models.dart';
import '../db/app_database.dart';
import 'business_transport.dart';
import 'entities.dart';

/// Adding and changing locations on the phone, online or not (slice 2 spec
/// §3.1, §8). Each write saves the row and queues its change in one
/// transaction: both happen or neither does. The change is sent when the
/// phone syncs, in the name of [actorId] (§4.1).
class LocationWrites {
  LocationWrites(this._db, this._queue);

  final AppDatabase _db;
  final OperationQueue _queue;

  /// A new location. The server picks [code] from the name when it is null;
  /// until then the location shows without one.
  Future<void> create(
    String businessId, {
    required String actorId,
    required String id,
    required LocationKind kind,
    required String name,
    String? code,
    required bool canSell,
  }) => _db.transaction(() async {
    await _db
        .into(_db.cachedLocations)
        .insert(
          CachedLocationsCompanion.insert(
            id: id,
            businessId: businessId,
            kind: kind.name,
            name: name,
            code: code ?? '',
            canSell: canSell,
            active: true,
            version: 0,
            position: await nextPosition(_db, businessId),
          ),
        );
    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.locations,
        id: id,
        data: {'id': id, 'kind': kind.name, 'name': name, 'code': ?code, 'canSell': canSell, actorKey: actorId},
      ),
      accountId: businessId,
    );
  });

  /// Changes the given fields of [locationId]. Nothing is queued when they
  /// already have these values.
  Future<void> update(
    String businessId,
    String locationId, {
    required String actorId,
    String? name,
    String? code,
    bool? canSell,
    bool? active,
  }) => _db.transaction(() async {
    final row = await (_db.select(_db.cachedLocations)..where((l) => l.id.equals(locationId))).getSingle();
    final changes = <String, Object>{
      if (name != null && name != row.name) 'name': name,
      if (code != null && code != row.code) 'code': code,
      if (canSell != null && canSell != row.canSell) 'canSell': canSell,
      if (active != null && active != row.active) 'active': active,
    };
    if (changes.isEmpty) return;
    final before = {for (final key in changes.keys) key: row.toJson()[key]};
    await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(locationId))).write(
      CachedLocationsCompanion(
        name: Value.absentIfNull(changes['name'] as String?),
        code: Value.absentIfNull(changes['code'] as String?),
        canSell: Value.absentIfNull(changes['canSell'] as bool?),
        active: Value.absentIfNull(changes['active'] as bool?),
      ),
    );
    await _queue.enqueue(
      SyncMutation.update(
        entity: SyncedEntity.locations,
        id: locationId,
        data: {...changes, actorKey: actorId, beforeKey: before},
        // Version 0 for a location not sent yet: synclane moves it to the
        // version the create gets, so the change is still checked (§4.9).
        baseVersion: '${row.version}',
      ),
      accountId: businessId,
    );
  });

  /// Undoes a change the person discarded from the sync screen, in the same
  /// transaction that cancels it: a new location goes, a changed one gets
  /// back what the change replaced.
  Future<void> undo(SyncOperation operation) async {
    if (operation.entityName != SyncedEntity.locations) return;
    final where = _db.cachedLocations.id.equals(operation.entityId);
    switch (operation.operationType) {
      case SyncOperationType.create:
        await (_db.delete(_db.cachedLocations)..where((_) => where & _db.cachedLocations.version.equals(0))).go();
      case SyncOperationType.update:
        final before = operation.payload[beforeKey];
        if (before is! Map<String, Object?>) return;
        await (_db.update(_db.cachedLocations)..where((_) => where)).write(
          CachedLocationsCompanion(
            name: Value.absentIfNull(before['name'] as String?),
            code: Value.absentIfNull(before['code'] as String?),
            canSell: Value.absentIfNull(before['canSell'] as bool?),
            active: Value.absentIfNull(before['active'] as bool?),
          ),
        );
      case SyncOperationType.delete:
        return;
    }
  }
}
