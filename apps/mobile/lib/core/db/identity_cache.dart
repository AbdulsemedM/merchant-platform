import 'dart:convert';

import 'package:drift/drift.dart';

import '../api/models.dart';
import 'app_database.dart';

/// The offline copy of who belongs where (slice 1 spec §8). The server is
/// the authority: every method that saves replaces what it covers with the
/// server's latest answer. Locations are the exception from slice 2: sync
/// keeps them, and the location form changes them here first.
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
      for (final b in await query.map((row) => row.readTable(_db.cachedBusinesses)).get())
        BusinessSummary(id: b.id, name: b.name, phone: b.phone, city: b.city, address: b.address, tin: b.tin),
    ];
  }

  /// People signed in on this phone who belong to [businessId], in the
  /// order they joined this phone's list.
  Future<List<String>> peopleIn(String businessId) async {
    final rows = await (_db.select(_db.cachedMemberships)
          ..where((m) => m.businessId.equals(businessId))
          ..orderBy([(m) => OrderingTerm.asc(m.rowId)]))
        .get();
    return [for (final r in rows) r.userId];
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
    // After the app's data was cleared, numbers go on from the server's last one.
    if (access.lastNumber > 0) {
      await _db.customStatement(
        'INSERT INTO sale_counters (business_id, last_number) VALUES (?, ?) '
        'ON CONFLICT (business_id) DO UPDATE SET last_number = max(last_number, excluded.last_number)',
        [business.id, access.lastNumber],
      );
    }
  });

  Future<BusinessAccess?> access(String userId, String businessId) => _accessQuery(userId, businessId).getSingleOrNull();

  /// [access], again each time it changes.
  Stream<BusinessAccess?> watchAccess(String userId, String businessId) => _accessQuery(userId, businessId).watchSingleOrNull();

  Selectable<BusinessAccess> _accessQuery(String userId, String businessId) =>
      (_db.select(_db.cachedAccess)..where((a) => a.userId.equals(userId) & a.businessId.equals(businessId))).map(
        (row) => BusinessAccess.fromJson({
          'membershipId': row.membershipId,
          'businessWideRole': row.businessWideRole,
          'permissionsByLocation': jsonDecode(row.permissionsByLocation),
          'deviceCode': row.deviceCode,
          'lockAfterMinutes': row.lockAfterMinutes,
        }),
      );

  /// Whether [userId] is an owner of at least one business saved on this phone.
  Future<bool> isOwnerAnywhere(String userId) async {
    final row = await (_db.select(_db.cachedAccess)
          ..where((a) => a.userId.equals(userId) & a.businessWideRole.equals('owner'))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  // ---- Locations ----

  /// [businessId]'s locations, in the server's order, then those added on
  /// this phone. Sync writes them (slice 2 spec §8).
  Future<List<Location>> locations(String businessId) => _locationsQuery(businessId).get();

  /// [locations], again each time they change.
  Stream<List<Location>> watchLocations(String businessId) => _locationsQuery(businessId).watch();

  Selectable<Location> _locationsQuery(String businessId) =>
      (_db.select(_db.cachedLocations)
            ..where((l) => l.businessId.equals(businessId))
            ..orderBy([(l) => OrderingTerm.asc(l.position)]))
          .map(
            (r) => Location(
              id: r.id,
              kind: LocationKind.values.byName(r.kind),
              name: r.name,
              code: r.code,
              canSell: r.canSell,
              active: r.active,
              version: r.version,
            ),
          );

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
    await (_db.delete(_db.carts)..where((c) => c.userId.equals(userId))).go();
    await (_db.delete(_db.cachedAccess)..where((a) => a.userId.equals(userId))).go();
    await (_db.delete(_db.cachedMemberships)..where((m) => m.userId.equals(userId))).go();
    await _prune();
  });

  /// This phone was removed from [businessId]: everything about it goes,
  /// for everyone (spec §4.10).
  Future<void> wipeBusiness(String businessId) =>
      (_db.delete(_db.cachedBusinesses)..where((b) => b.id.equals(businessId))).go();

  /// Stores the details the server just accepted; the business feed brings
  /// them to the other phones.
  Future<void> saveBusiness(BusinessSummary business) => _upsertBusiness(business);

  // ---- Internals ----

  Future<void> _upsertBusiness(BusinessSummary b) => _db
      .into(_db.cachedBusinesses)
      .insertOnConflictUpdate(
        CachedBusinessesCompanion.insert(
          id: b.id,
          name: b.name,
          phone: Value(b.phone),
          city: Value(b.city),
          address: Value(b.address),
          tin: Value(b.tin),
        ),
      );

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
