import 'dart:convert';

import 'package:drift/drift.dart';

import '../api/models.dart';
import 'app_database.dart';

/// The offline copy of who belongs where (slice 1 spec §8). The server is
/// the authority: every method that saves replaces what it covers with the
/// server's latest answer. Nothing here is edited locally.
///
/// A business stays on the phone while at least one person signed in here
/// belongs to it; its locations and access rows go with it.
class IdentityCache {
  IdentityCache(this._db);

  final AppDatabase _db;

  // ---- Businesses ----

  /// Replaces the list of businesses [userId] belongs to.
  Future<void> saveBusinesses(String userId, List<BusinessSummary> businesses) => _db.transaction(() async {
    for (final b in businesses) {
      await _upsertBusiness(b);
    }
    await (_db.delete(_db.cachedMemberships)..where((m) => m.userId.equals(userId))).go();
    await _db.batch(
      (batch) => batch.insertAll(_db.cachedMemberships, [
        for (final (i, b) in businesses.indexed) CachedMembershipsCompanion.insert(userId: userId, businessId: b.id, position: i),
      ]),
    );
    await _prune();
  });

  Future<List<BusinessSummary>> businesses(String userId) async {
    final query = _db.select(_db.cachedBusinesses).join([
      innerJoin(_db.cachedMemberships, _db.cachedMemberships.businessId.equalsExp(_db.cachedBusinesses.id)),
    ])
      ..where(_db.cachedMemberships.userId.equals(userId))
      ..orderBy([OrderingTerm.asc(_db.cachedMemberships.position)]);
    return [
      for (final row in await query.get())
        BusinessSummary(
          id: row.readTable(_db.cachedBusinesses).id,
          name: row.readTable(_db.cachedBusinesses).name,
          phone: row.readTable(_db.cachedBusinesses).phone,
        ),
    ];
  }

  // ---- Access ----

  /// Saves [userId]'s access in [business]. The business and the person's
  /// membership are added if the list hasn't been saved yet (a business
  /// just created or joined opens before the next list).
  Future<void> saveAccess(String userId, BusinessSummary business, BusinessAccess access) => _db.transaction(() async {
    await _remember(userId, business);
    await _db
        .into(_db.cachedAccess)
        .insertOnConflictUpdate(
          CachedAccessCompanion.insert(
            userId: userId,
            businessId: business.id,
            membershipId: access.membershipId,
            businessWideRole: Value(access.businessWideRole),
            deviceCode: access.deviceCode,
            permissionsByLocation: jsonEncode(access.toJson()['permissionsByLocation']),
            lockAfterMinutes: Value(access.lockAfterMinutes),
            fetchedAt: DateTime.now(),
          ),
        );
  });

  Future<BusinessAccess?> access(String userId, String businessId) async {
    final row = await (_db.select(
      _db.cachedAccess,
    )..where((a) => a.userId.equals(userId) & a.businessId.equals(businessId))).getSingleOrNull();
    if (row == null) return null;
    return BusinessAccess.fromJson({
      'membershipId': row.membershipId,
      'businessWideRole': row.businessWideRole,
      'permissionsByLocation': jsonDecode(row.permissionsByLocation),
      'deviceCode': row.deviceCode,
      'lockAfterMinutes': row.lockAfterMinutes,
    });
  }

  /// Whether [userId] is an owner of at least one business saved on this phone.
  Future<bool> isOwnerAnywhere(String userId) async {
    final row = await (_db.select(_db.cachedAccess)
          ..where((a) => a.userId.equals(userId) & a.businessWideRole.equals('owner'))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  // ---- Locations ----

  /// Replaces [business]'s locations; [userId] is the person who fetched them.
  Future<void> saveLocations(String userId, BusinessSummary business, List<Location> locations) => _db.transaction(() async {
    await _remember(userId, business);
    await (_db.delete(_db.cachedLocations)..where((l) => l.businessId.equals(business.id))).go();
    await _db.batch(
      (batch) => batch.insertAll(_db.cachedLocations, [
        for (final (i, l) in locations.indexed)
          CachedLocationsCompanion.insert(
            position: i,
            id: l.id,
            businessId: business.id,
            kind: l.kind.name,
            name: l.name,
            code: l.code,
            canSell: l.canSell,
            active: l.active,
            version: l.version,
          ),
      ]),
    );
  });

  /// In the order the server listed them.
  Future<List<Location>> locations(String businessId) async {
    final rows = await (_db.select(_db.cachedLocations)
          ..where((l) => l.businessId.equals(businessId))
          ..orderBy([(l) => OrderingTerm.asc(l.position)]))
        .get();
    return [
      for (final r in rows)
        Location(
          id: r.id,
          kind: LocationKind.values.byName(r.kind),
          name: r.name,
          code: r.code,
          canSell: r.canSell,
          active: r.active,
          version: r.version,
        ),
    ];
  }

  // ---- Removal ----

  /// [userId] no longer belongs to [businessId] (access removed). The
  /// business stays if someone else on this phone still belongs to it.
  Future<void> removeMembership(String userId, String businessId) => _db.transaction(() async {
    await (_db.delete(_db.cachedAccess)..where((a) => a.userId.equals(userId) & a.businessId.equals(businessId))).go();
    await (_db.delete(_db.cachedMemberships)..where((m) => m.userId.equals(userId) & m.businessId.equals(businessId))).go();
    await _prune();
  });

  /// [userId] left this phone (signed out, forgot their PIN, refresh refused).
  Future<void> forgetUser(String userId) => _db.transaction(() async {
    await (_db.delete(_db.cachedAccess)..where((a) => a.userId.equals(userId))).go();
    await (_db.delete(_db.cachedMemberships)..where((m) => m.userId.equals(userId))).go();
    await _prune();
  });

  /// This phone was removed from [businessId]: everything about it goes,
  /// for everyone (spec §4.10).
  Future<void> wipeBusiness(String businessId) =>
      (_db.delete(_db.cachedBusinesses)..where((b) => b.id.equals(businessId))).go();

  // ---- Internals ----

  Future<void> _upsertBusiness(BusinessSummary b) => _db
      .into(_db.cachedBusinesses)
      .insertOnConflictUpdate(CachedBusinessesCompanion.insert(id: b.id, name: b.name, phone: Value(b.phone)));

  Future<void> _remember(String userId, BusinessSummary business) async {
    await _upsertBusiness(business);
    final last = _db.cachedMemberships.position.max();
    final next = await (_db.selectOnly(_db.cachedMemberships)
          ..addColumns([last])
          ..where(_db.cachedMemberships.userId.equals(userId)))
        .map((r) => r.read(last))
        .getSingle();
    await _db
        .into(_db.cachedMemberships)
        .insert(
          CachedMembershipsCompanion.insert(userId: userId, businessId: business.id, position: (next ?? -1) + 1),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Drops businesses nobody on this phone belongs to; their rows cascade.
  Future<void> _prune() => _db.customStatement(
    'DELETE FROM cached_businesses WHERE id NOT IN (SELECT business_id FROM cached_memberships)',
  );
}
