import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../customers/customers.dart';
import '../db/app_database.dart';
import 'business_transport.dart';
import 'stock_sync.dart' show isQuarantined;

// What customers owe (slice 6 spec §4, §8), by the rule stock balances
// follow: the server's balance has a version that rises by one per entry,
// and the phone adds its own entries that version doesn't include yet.

/// Stores [balance] (`{id, balanceSantim, version, lastPaidAt}`, the id being
/// the customer's) unless the phone already has the same or a later version.
Future<void> storeCustomerBalance(AppDatabase db, String businessId, Map<String, Object?> balance) async {
  final customerId = balance['id']! as String;
  final version = balance['version']! as int;
  final t = db.cachedCustomerBalances;
  final current = await (db.select(t)..where((b) => b.customerId.equals(customerId))).getSingleOrNull();
  if (current != null && current.version >= version) {
    if (current.stale) {
      await (db.update(t)..where((b) => b.customerId.equals(customerId))).write(const CachedCustomerBalancesCompanion(stale: Value(false)));
    }
    return;
  }
  await db
      .into(t)
      .insertOnConflictUpdate(
        CachedCustomerBalancesCompanion.insert(
          customerId: customerId,
          businessId: businessId,
          balanceSantim: balance['balanceSantim']! as int,
          version: version,
          lastPaidAt: Value(switch (balance['lastPaidAt']) {
            final String at => DateTime.parse(at),
            _ => null,
          }),
          stale: const Value(false),
        ),
      );
  // Entries the balance now includes are no longer needed here.
  await (db.delete(db.localCustomerEntries)
        ..where((e) => e.customerId.equals(customerId) & e.status.equals('confirmed') & e.balanceVersion.isSmallerOrEqualValue(version)))
      .go();
}

/// Saves a change to a debt made on this phone, in the transaction that
/// saves the sale, return or payment it's from, whose [id] it has.
Future<void> saveCustomerEntry(
  AppDatabase db,
  String businessId, {
  required String id,
  required String customerId,
  required String locationId,
  required String kind,
  required int amountSantim,
  String? number,
  int? totalSantim,
  String? reason,
  String? note,
  required String actorId,
  String? actorName,
  required DateTime occurredAt,
}) => db
    .into(db.localCustomerEntries)
    .insert(
      LocalCustomerEntriesCompanion.insert(
        id: id,
        businessId: businessId,
        customerId: customerId,
        locationId: locationId,
        kind: kind,
        amountSantim: amountSantim,
        number: Value(number),
        totalSantim: Value(totalSantim),
        reason: Value(reason),
        note: Value(note),
        actorUserId: actorId,
        actorName: Value(actorName),
        occurredAt: occurredAt,
      ),
    );

/// Drops an entry the server never recorded, when what made it is discarded.
Future<void> forgetCustomerEntry(AppDatabase db, String id) =>
    (db.delete(db.localCustomerEntries)..where((e) => e.id.equals(id) & e.status.equals('pending'))).go();

/// What the server did with this phone's entry [id]: held it for the owner,
/// or recorded it, answering `{ entry: { balanceVersion }, balance }`.
Future<void> settleCustomerEntry(AppDatabase db, SyncAcknowledgement acknowledgement, String id) async {
  final row = db.update(db.localCustomerEntries)..where((e) => e.id.equals(id));
  if (isQuarantined(acknowledgement.response)) {
    await row.write(const LocalCustomerEntriesCompanion(status: Value('quarantined')));
    return;
  }
  if (acknowledgement.response.body case {
    'customer': {'entry': {'balanceVersion': final int version}, 'balance': final Map<String, Object?> balance},
  }) {
    await row.write(LocalCustomerEntriesCompanion(status: const Value('confirmed'), balanceVersion: Value(version)));
    await storeCustomerBalance(db, acknowledgement.accountId, balance);
  }
}

/// Writes pulled balances into `cached_customer_balances`.
class CustomerBalancesAdapter extends SyncEntityAdapter {
  const CustomerBalancesAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    if (changes.isEmpty) return;
    final businessId = changes.first.accountId!;
    if (await (_db.select(_db.cachedBusinesses)..where((b) => b.id.equals(businessId))).getSingleOrNull() == null) return;
    for (final change in changes) {
      if (change.type != RemoteChangeType.upsert || change.data == null) continue;
      await storeCustomerBalance(_db, businessId, change.data!);
    }
  }

  /// Whether the phone may see customers changed: what the server no longer
  /// sends is deleted at the end (§5).
  @override
  Future<void> prepareFullResyncFor(String accountId) => (_db.update(
    _db.cachedCustomerBalances,
  )..where((b) => b.businessId.equals(accountId))).write(const CachedCustomerBalancesCompanion(stale: Value(true)));

  @override
  Future<void> completeFullResyncFor(String accountId) =>
      (_db.delete(_db.cachedCustomerBalances)..where((b) => b.businessId.equals(accountId) & b.stale.equals(true))).go();
}

/// The server's answer to money received: `{ payment, customer }`, or a quarantine.
class CustomerPaymentsAdapter extends SyncEntityAdapter {
  const CustomerPaymentsAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {}

  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final id = acknowledgement.entityId;
    await settleCustomerEntry(_db, acknowledgement, id);
    await (_db.update(_db.localCustomerPayments)..where((p) => p.id.equals(id))).write(
      LocalCustomerPaymentsCompanion(status: Value(isQuarantined(acknowledgement.response) ? 'quarantined' : 'recorded')),
    );
  }
}

/// The server's answer to an old debt or a correction: `{ customer }`, or a quarantine.
class CustomerEntriesAdapter extends SyncEntityAdapter {
  const CustomerEntriesAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {}

  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) =>
      settleCustomerEntry(_db, acknowledgement, acknowledgement.entityId);
}

/// Settles an edit of a customer someone else changed first (§3.7): when
/// they changed other details, both changes are kept. When it was the same
/// detail, the person is asked on the sync screen.
ConflictResolution settleCustomerEdit(SyncOperation local, SyncConflict conflict) {
  if (local.payload[beforeKey] is! Map<String, Object?> || conflict.remoteData == null) return const UseRemote();
  return changedByBoth(local, conflict).isEmpty ? const UseLocal() : const RequireManualResolution();
}

/// The details that [local] and someone else both changed, to different
/// things, with the two values.
Map<String, ({Object? mine, Object? theirs})> changedByBoth(SyncOperation local, SyncConflict conflict) {
  final before = local.payload[beforeKey];
  final remote = conflict.remoteData;
  if (before is! Map<String, Object?> || remote == null) return const {};
  // The server writes phone numbers in one form, whatever was typed.
  Object? comparable(String field, Object? value) => field == 'phone' ? phoneDigits(value as String?) : value;
  return {
    for (final field in before.keys)
      if (comparable(field, remote[field]) case final now
          when now != comparable(field, before[field]) && now != comparable(field, local.payload[field]))
        field: (mine: local.payload[field], theirs: remote[field]),
  };
}
