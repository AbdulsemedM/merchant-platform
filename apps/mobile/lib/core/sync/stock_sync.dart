import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../db/app_database.dart';

// Stock (slice 4 spec §8). The server keeps each balance with a version that
// rises by one per movement, and answers each pushed movement with the
// version it produced. The phone shows the pulled balance plus its own
// movements that version doesn't include yet, so a movement is never
// counted twice or left out, whatever order pushes and pulls finish in.

/// Stores [balance] (`{locationId, productId, quantityMilli, version}`)
/// unless the phone already has the same or a later version.
Future<void> storeBalance(AppDatabase db, String businessId, Map<String, Object?> balance) async {
  final locationId = balance['locationId']! as String;
  final productId = balance['productId']! as String;
  final version = balance['version']! as int;
  final t = db.cachedStockBalances;
  final current = await (db.select(t)..where((b) => b.locationId.equals(locationId) & b.productId.equals(productId))).getSingleOrNull();
  if (current != null && current.version >= version) {
    if (current.stale) {
      await (db.update(t)..where((b) => b.locationId.equals(locationId) & b.productId.equals(productId))).write(
        const CachedStockBalancesCompanion(stale: Value(false)),
      );
    }
    return;
  }
  await db
      .into(t)
      .insertOnConflictUpdate(
        CachedStockBalancesCompanion.insert(
          businessId: businessId,
          locationId: locationId,
          productId: productId,
          quantityMilli: balance['quantityMilli']! as int,
          version: version,
          stale: const Value(false),
        ),
      );
  await _forgetIncluded(db, locationId, productId, version);
}

/// Movements the stored balance now includes are no longer needed here.
Future<void> _forgetIncluded(AppDatabase db, String locationId, String productId, int version) =>
    (db.delete(db.stockMovements)..where(
          (m) =>
              m.locationId.equals(locationId) &
              m.productId.equals(productId) &
              m.status.equals('confirmed') &
              m.balanceVersion.isSmallerOrEqualValue(version),
        ))
        .go();

/// Whether the server held a command for the owner's review (`202`, slice 2 spec §4.10).
bool isQuarantined(SyncResponse response) =>
    response.statusCode == 202 || (response.body is Map && (response.body! as Map)['status'] == 'quarantined');

/// Writes pulled balances into `cached_stock_balances`.
class StockBalancesAdapter extends SyncEntityAdapter {
  const StockBalancesAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    if (changes.isEmpty) return;
    final businessId = changes.first.accountId!;
    if (await (_db.select(_db.cachedBusinesses)..where((b) => b.id.equals(businessId))).getSingleOrNull() == null) return;
    for (final change in changes) {
      if (change.type != RemoteChangeType.upsert || change.data == null) continue;
      await storeBalance(_db, businessId, change.data!);
    }
  }

  /// The locations the phone may see changed: balances the server no longer
  /// sends are deleted at the end.
  @override
  Future<void> prepareFullResyncFor(String accountId) => (_db.update(
    _db.cachedStockBalances,
  )..where((b) => b.businessId.equals(accountId))).write(const CachedStockBalancesCompanion(stale: Value(true)));

  @override
  Future<void> completeFullResyncFor(String accountId) =>
      (_db.delete(_db.cachedStockBalances)..where((b) => b.businessId.equals(accountId) & b.stale.equals(true))).go();
}

/// The server's answer to an opening stock or adjustment:
/// `{ movement: { balanceVersion, … }, balance: { … } }`, or a quarantine.
class StockMovementsAdapter extends SyncEntityAdapter {
  const StockMovementsAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {}

  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final id = acknowledgement.entityId;
    final row = _db.update(_db.stockMovements)..where((m) => m.id.equals(id));
    final body = acknowledgement.response.body;
    if (isQuarantined(acknowledgement.response)) {
      await row.write(const StockMovementsCompanion(status: Value('quarantined')));
      return;
    }
    if (body case {'movement': {'balanceVersion': final int version}, 'balance': final Map<String, Object?> balance}) {
      await row.write(StockMovementsCompanion(status: const Value('confirmed'), balanceVersion: Value(version)));
      await storeBalance(_db, acknowledgement.accountId, balance);
    }
  }
}

/// The server's answer to a count: `{ id, movements: [...], balances: [...] }`,
/// one movement per difference, or a quarantine.
class StockCountsAdapter extends SyncEntityAdapter {
  const StockCountsAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {}

  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final countId = acknowledgement.entityId;
    final mine = _db.update(_db.stockMovements)..where((m) => m.countId.equals(countId) & m.status.equals('pending'));
    if (isQuarantined(acknowledgement.response)) {
      await mine.write(const StockMovementsCompanion(status: Value('quarantined')));
      return;
    }
    final body = acknowledgement.response.body;
    if (body is! Map<String, Object?>) return;
    for (final raw in (body['movements'] as List<Object?>?) ?? const []) {
      final m = raw! as Map<String, Object?>;
      await (_db.update(_db.stockMovements)
            ..where((r) => r.countId.equals(countId) & r.productId.equals(m['productId']! as String) & r.status.equals('pending')))
          .write(StockMovementsCompanion(status: const Value('confirmed'), balanceVersion: Value(m['balanceVersion']! as int)));
    }
    // A difference the server didn't record (none left): nothing to add.
    await mine.write(const StockMovementsCompanion(status: Value('confirmed'), balanceVersion: Value(0)));
    for (final raw in (body['balances'] as List<Object?>?) ?? const []) {
      await storeBalance(_db, acknowledgement.accountId, raw! as Map<String, Object?>);
    }
  }
}
