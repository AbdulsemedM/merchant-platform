import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../api/models.dart';
import '../catalog/name_search.dart';
import '../customers/customers.dart';
import '../db/app_database.dart';
import '../sales/sales.dart';
import 'business_transport.dart';
import 'catalog_writes.dart' show Change;
import 'customer_sync.dart';
import 'entities.dart';
import 'payment_writes.dart';

/// Customers and the money received from them on the phone, online or not
/// (slice 6 spec §3, §8). Each write saves its rows and queues the command
/// in one transaction, in the name of `actorId`.
class CustomerWrites {
  CustomerWrites(this._db, this._queue) : _store = CustomerStore(_db);

  final AppDatabase _db;
  final OperationQueue _queue;
  final CustomerStore _store;

  Future<void> create(String businessId, {required String actorId, required String id, required String name, String? phone, String? note}) =>
      _db.transaction(() async {
        await _db
            .into(_db.cachedCustomers)
            .insert(
              CachedCustomersCompanion.insert(
                id: id,
                businessId: businessId,
                name: name,
                nameNorm: normalizeName(name),
                phone: Value(phone),
                phoneDigits: Value(phoneDigits(phone)),
                note: Value(note),
                version: 0,
              ),
            );
        await _queue.enqueue(
          SyncMutation.create(
            entity: SyncedEntity.customers,
            id: id,
            data: {'id': id, 'name': name, 'phone': ?phone, 'note': ?note, actorKey: actorId},
          ),
          accountId: businessId,
        );
      });

  /// Sends only the details that changed, with what they replaced: that is
  /// how two people's changes to different details are both kept (§3.7).
  Future<void> update(
    String businessId,
    String id, {
    required String actorId,
    String? name,
    Change<String>? phone,
    Change<String>? note,
    Change<int>? creditLimit,
    bool? archived,
  }) => _db.transaction(() async {
    final row = await (_db.select(_db.cachedCustomers)..where((c) => c.id.equals(id))).getSingle();
    final changes = <String, Object?>{
      if (name != null && name != row.name) 'name': name,
      if (phone != null && phone.to != row.phone) 'phone': phone.to,
      if (note != null && note.to != row.note) 'note': note.to,
      if (creditLimit != null && creditLimit.to != row.creditLimitSantim) 'creditLimitSantim': creditLimit.to,
      if (archived != null && archived != row.archived) 'archived': archived,
    };
    if (changes.isEmpty) return;
    final all = {'name': row.name, 'phone': row.phone, 'note': row.note, 'creditLimitSantim': row.creditLimitSantim, 'archived': row.archived};
    await _write(id, changes);
    await _queue.enqueue(
      SyncMutation.update(
        entity: SyncedEntity.customers,
        id: id,
        data: {
          ...changes,
          actorKey: actorId,
          beforeKey: {for (final field in changes.keys) field: all[field]},
        },
        baseVersion: '${row.version}',
      ),
      accountId: businessId,
    );
  });

  /// Records money received from [customer] (§4.4): the payment, its entry,
  /// its number and the queued command, or nothing. The caller makes [id]
  /// once per payment: recording it again changes nothing. Answers its number.
  Future<String> receive(
    String businessId, {
    required String id,
    required String actorId,
    String? actorName,
    required Customer customer,
    required Location location,
    required String deviceCode,
    required List<Payment> payments,
    required DateTime occurredAt,
  }) => _db.transaction(() async {
    final done = await (_db.select(_db.localCustomerPayments)..where((p) => p.id.equals(id))).getSingleOrNull();
    if (done != null) return done.number;

    final total = payments.fold(0, (sum, p) => sum + p.amountSantim);
    if (total <= 0) throw ArgumentError('No money received.');
    checkPaid(payments, total);
    // As it is now: another change may have arrived while the amount was typed.
    final owed = (await _store.one(businessId, customer.id))?.owedSantim ?? customer.owedSantim;

    final number = await nextNumber(_db, businessId, location, deviceCode);
    await _db
        .into(_db.localCustomerPayments)
        .insert(
          LocalCustomerPaymentsCompanion.insert(
            id: id,
            businessId: businessId,
            customerId: customer.id,
            customerName: customer.name,
            locationId: location.id,
            number: number,
            totalSantim: total,
            owedAfterSantim: owed - total,
            actorUserId: actorId,
            actorName: Value(actorName),
            occurredAt: occurredAt,
          ),
        );
    await savePayments(_db, payments, customerPaymentId: id);
    await saveCustomerEntry(
      _db,
      businessId,
      id: id,
      customerId: customer.id,
      locationId: location.id,
      kind: 'payment',
      amountSantim: -total,
      number: number,
      totalSantim: total,
      actorId: actorId,
      actorName: actorName,
      occurredAt: occurredAt,
    );
    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.customerPayments,
        id: id,
        data: {
          'id': id,
          'customerId': customer.id,
          'locationId': location.id,
          'number': number,
          'totalSantim': total,
          'payments': [for (final p in payments) p.toJson()],
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
    return number;
  });

  /// Records what [customer] owed before Vexon ([reason] null), or a
  /// correction of [amountSantim], positive when they owe more (§3.5). The
  /// caller makes [id] once: recording it again changes nothing.
  Future<void> correct(
    String businessId, {
    required String id,
    required String actorId,
    String? actorName,
    required Customer customer,
    required Location location,
    String? reason,
    required int amountSantim,
    String? note,
    required DateTime occurredAt,
  }) => _db.transaction(() async {
    if (await (_db.select(_db.localCustomerEntries)..where((e) => e.id.equals(id))).getSingleOrNull() != null) return;
    if (amountSantim == 0 || (reason == null && amountSantim < 0) || (reason == 'wont_be_paid' && amountSantim > 0)) {
      throw ArgumentError('Not an old debt or a correction: $amountSantim.');
    }
    if (reason == 'other' && note == null) throw ArgumentError('Say why.');
    final kind = reason == null ? 'opening' : 'correction';
    await saveCustomerEntry(
      _db,
      businessId,
      id: id,
      customerId: customer.id,
      locationId: location.id,
      kind: kind,
      reason: reason,
      amountSantim: amountSantim,
      note: note,
      actorId: actorId,
      actorName: actorName,
      occurredAt: occurredAt,
    );
    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.customerEntries,
        id: id,
        data: {
          'id': id,
          'customerId': customer.id,
          'locationId': location.id,
          'kind': kind,
          'reason': ?reason,
          'amountSantim': amountSantim,
          'note': ?note,
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
  });

  /// Keeps what the server answered online that [balance]'s customer owes.
  Future<void> storeBalance(String businessId, Map<String, Object?> balance) =>
      _db.transaction(() => storeCustomerBalance(_db, businessId, balance));

  /// What is left to send of [operation] when the person keeps the other
  /// person's version of the details both changed (§3.7), which the phone
  /// then shows. Null when nothing is.
  Future<Map<String, Object?>?> keepTheirs(SyncOperation operation, SyncConflict conflict) async {
    final theirs = changedByBoth(operation, conflict);
    final before = operation.payload[beforeKey]! as Map<String, Object?>;
    final kept = [
      for (final field in before.keys)
        if (!theirs.containsKey(field)) field,
    ];
    if (kept.isEmpty) return null;
    await _write(operation.entityId, {for (final e in theirs.entries) e.key: e.value.theirs});
    return {
      for (final field in kept) field: operation.payload[field],
      actorKey: operation.payload[actorKey],
      beforeKey: {for (final field in kept) field: before[field]},
    };
  }

  /// Undoes a change the person discarded from the sync screen, in the same
  /// transaction that cancels it.
  Future<void> undo(SyncOperation operation) async {
    final id = operation.entityId;
    switch (operation.entityName) {
      case SyncedEntity.customers when operation.operationType == SyncOperationType.create:
        await (_db.delete(_db.cachedCustomers)..where((c) => c.id.equals(id) & c.version.equals(0))).go();
      case SyncedEntity.customers:
        if (operation.payload[beforeKey] case final Map<String, Object?> before) await _write(id, before);
      case SyncedEntity.customerEntries:
        await forgetCustomerEntry(_db, id);
      case SyncedEntity.customerPayments:
        await forgetCustomerEntry(_db, id);
        await (_db.delete(_db.localCustomerPayments)..where((p) => p.id.equals(id) & p.status.equals('pending'))).go();
      default:
    }
  }

  /// Writes the details in [values], and leaves the others.
  Future<void> _write(String id, Map<String, Object?> values) {
    Value<T?> value<T extends Object>(String field) => values.containsKey(field) ? Value(values[field] as T?) : const Value.absent();
    final name = values['name'] as String?;
    return (_db.update(_db.cachedCustomers)..where((c) => c.id.equals(id))).write(
      CachedCustomersCompanion(
        name: Value.absentIfNull(name),
        nameNorm: name == null ? const Value.absent() : Value(normalizeName(name)),
        phone: value<String>('phone'),
        phoneDigits: values.containsKey('phone') ? Value(phoneDigits(values['phone'] as String?)) : const Value.absent(),
        note: value<String>('note'),
        creditLimitSantim: value<int>('creditLimitSantim'),
        archived: Value.absentIfNull(values['archived'] as bool?),
      ),
    );
  }
}
