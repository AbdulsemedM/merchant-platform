import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../catalog/name_search.dart';
import '../db/app_database.dart';
import '../sales/sales.dart';

/// A customer and what they owe, as this phone knows it (slice 6 spec §4).
@immutable
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.note,
    this.creditLimitSantim,
    this.archived = false,
    required this.version,
    this.owedSantim = 0,
    this.lastPaidAt,
  });

  final String id;
  final String name;
  final String? phone;
  final String? note;

  /// The most they may owe; null: no limit, 0: no credit.
  final int? creditLimitSantim;
  final bool archived;

  /// The server's version; 0 until it has been sent.
  final int version;

  /// Below zero when they paid ahead.
  final int owedSantim;
  final DateTime? lastPaidAt;

  bool get isSent => version > 0;
}

/// One change to a debt (§4.2), from this phone or the server's history.
@immutable
class CustomerEntry {
  const CustomerEntry({
    required this.id,
    required this.kind,
    this.reason,
    required this.amountSantim,
    this.paymentId,
    this.number,
    this.totalSantim,
    this.note,
    this.actorName,
    this.balanceSantim,
    this.cancelled = false,
    this.payments = const [],
    required this.locationId,
    required this.occurredAt,
    this.status = SaleStatus.recorded,
  });

  final String id;

  /// `opening`, `sale`, `return`, `payment`, `payment_cancelled` or `correction`.
  final String kind;

  /// A correction's: `wont_be_paid`, `mistake` or `other`.
  final String? reason;

  /// Positive when they owe more.
  final int amountSantim;
  final String? paymentId;

  /// The sale's, return's or payment's.
  final String? number;

  /// The whole sale, return or payment, of which [amountSantim] is the part that changed the debt.
  final int? totalSantim;
  final String? note;
  final String? actorName;

  /// What they owed after it, from the server; the phone works out its own ([owedAfter]).
  final int? balanceSantim;

  /// A payment cancelled later.
  final bool cancelled;

  /// How a payment was made; only from the server.
  final List<Payment> payments;
  final String locationId;
  final DateTime occurredAt;
  final SaleStatus status;

  factory CustomerEntry.fromJson(Map<String, dynamic> json) => CustomerEntry(
    id: json['id'] as String,
    kind: json['kind'] as String,
    reason: json['reason'] as String?,
    amountSantim: json['amountSantim'] as int,
    paymentId: json['paymentId'] as String?,
    number: json['number'] as String?,
    totalSantim: json['totalSantim'] as int?,
    note: json['note'] as String?,
    actorName: json['actorName'] as String?,
    balanceSantim: json['balanceSantim'] as int,
    cancelled: json['cancelled'] as bool,
    payments: [for (final p in json['payments'] as List) Payment.fromJson(p as Map<String, dynamic>)],
    locationId: json['locationId'] as String,
    occurredAt: DateTime.parse(json['occurredAt'] as String).toLocal(),
  );
}

/// A page of a customer's history, newest first (`GET /customers/:id/entries`).
typedef CustomerHistoryPage = ({List<CustomerEntry> entries, int startSantim, String? next});

/// What they owed after each of this phone's [waiting] entries, newest first,
/// when they owe [owedSantim] now. Null for one the server holds: it doesn't count.
List<int?> owedAfter(int owedSantim, List<CustomerEntry> waiting) {
  final result = <int?>[];
  var after = owedSantim;
  for (final e in waiting) {
    final counts = e.status != SaleStatus.quarantined;
    result.add(counts ? after : null);
    if (counts) after -= e.amountSantim;
  }
  return result;
}

/// Money received from a customer on this phone (§4.4).
@immutable
class CustomerPayment {
  const CustomerPayment({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.locationId,
    required this.number,
    required this.totalSantim,
    required this.payments,
    required this.owedAfterSantim,
    this.actorName,
    this.cancelled = false,
    required this.occurredAt,
    this.status = SaleStatus.recorded,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String locationId;
  final String number;
  final int totalSantim;
  final List<Payment> payments;

  /// Null while the server holds it: it doesn't count yet.
  final int? owedAfterSantim;
  final String? actorName;
  final bool cancelled;
  final DateTime occurredAt;
  final SaleStatus status;
}

/// The digits of a phone number without its country code or leading zero, so
/// that `0911 22 33 44` and `+251911223344` are the same number. Other
/// countries' keep their code.
String phoneDigits(String? phone) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.replaceFirst(RegExp(r'^(?:251|0)(?=[79]\d*$)'), '');
}

enum CustomerFilter {
  /// Who owes, or has paid ahead, archived or not (§4.1).
  owing,

  /// Everyone who isn't archived.
  all,
  archived,
}

/// Reads customers from the phone's copy (§8).
class CustomerStore {
  CustomerStore(this._db);

  final AppDatabase _db;

  Set<ResultSetImplementation<Table, Object?>> get _tables => {_db.cachedCustomers, _db.cachedCustomerBalances, _db.localCustomerEntries};

  /// Customers of [businessId]. Without a [query], [filter] chooses who, those
  /// who owe most first; a [query] finds a name or phone number among
  /// everyone who isn't archived, and the archived ones who owe.
  Stream<List<Customer>> watch(String businessId, {String query = '', CustomerFilter filter = CustomerFilter.all, int limit = -1}) {
    final name = normalizeName(query);
    // "Abebe 2" is a name, not part of a number.
    final digits = RegExp(r'\p{L}', unicode: true).hasMatch(query) ? '' : phoneDigits(query);
    final searching = name.isNotEmpty;
    final where = [
      switch (filter) {
        CustomerFilter.archived => 'archived = 1',
        CustomerFilter.owing when !searching => 'owed <> 0',
        CustomerFilter.owing || CustomerFilter.all => searching ? '(archived = 0 OR owed <> 0)' : 'archived = 0',
      },
      if (searching)
        "(name_norm LIKE ? ESCAPE '\\'${digits.isEmpty ? '' : ' OR phone_digits LIKE ?'})",
    ];
    return _db
        .customSelect(
          'SELECT * FROM ($_owing) WHERE ${where.join(' AND ')} ORDER BY '
          '${searching
              ? r"name_norm LIKE ? ESCAPE '\' DESC, "
              : filter == CustomerFilter.owing
              ? 'owed DESC, '
              : ''}'
          'name_norm, id LIMIT ?',
          variables: [
            Variable(businessId),
            if (searching) Variable('%${_escape(name)}%'),
            if (digits.isNotEmpty) Variable('%$digits%'),
            if (searching) Variable('${_escape(name)}%'),
            Variable(limit),
          ],
          readsFrom: _tables,
        )
        .watch()
        .map((rows) => [for (final r in rows) _customer(r)]);
  }

  Stream<Customer?> watchOne(String businessId, String id) => _one(businessId, id).watchSingleOrNull();

  Future<Customer?> one(String businessId, String id) => _one(businessId, id).getSingleOrNull();

  Selectable<Customer> _one(String businessId, String id) => _db
      .customSelect('SELECT * FROM ($_owing AND c.id = ?)', variables: [Variable(businessId), Variable(id)], readsFrom: _tables)
      .map(_customer);

  /// What all customers of [businessId] who owe, owe together. What others paid ahead isn't taken off.
  Stream<int> watchTotalOwed(String businessId) => _db
      .customSelect(
        'SELECT COALESCE(SUM(owed), 0) AS total FROM ($_owing) WHERE owed > 0',
        variables: [Variable(businessId)],
        readsFrom: _tables,
      )
      .watchSingle()
      .map((r) => r.read<int>('total'));

  /// A customer other than [exceptId] with this name or phone number, archived
  /// ones last (§3.2). The same number tells more than the same name.
  Future<({Customer customer, bool samePhone})?> alike(String businessId, {required String name, String? phone, String? exceptId}) async {
    final digits = phoneDigits(phone);
    final rows = await _db
        .customSelect(
          "SELECT * FROM ($_owing) WHERE id <> ? AND ((phone_digits <> '' AND phone_digits = ?) OR name_norm = ?) "
          'ORDER BY phone_digits = ? DESC, archived, id LIMIT 1',
          variables: [Variable(businessId), Variable(exceptId ?? ''), Variable(digits), Variable(normalizeName(name)), Variable(digits)],
        )
        .get();
    if (rows.isEmpty) return null;
    return (customer: _customer(rows.single), samePhone: digits.isNotEmpty && rows.single.read<String>('phone_digits') == digits);
  }

  /// This phone's entries for [customerId] that the pulled balance doesn't
  /// include yet, and those the server holds for the owner, newest first.
  Stream<List<CustomerEntry>> watchWaiting(String customerId) => _db
      .customSelect(
        'SELECT e.* FROM local_customer_entries e LEFT JOIN cached_customer_balances b ON b.customer_id = e.customer_id '
        "WHERE e.customer_id = ? AND (e.status <> 'confirmed' OR e.balance_version > COALESCE(b.version, 0)) "
        'ORDER BY e.occurred_at DESC, e.id DESC',
        variables: [Variable(customerId)],
        readsFrom: _tables,
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            CustomerEntry(
              id: r.read<String>('id'),
              kind: r.read<String>('kind'),
              reason: r.readNullable<String>('reason'),
              amountSantim: r.read<int>('amount_santim'),
              paymentId: r.read<String>('kind') == 'payment' ? r.read<String>('id') : null,
              number: r.readNullable<String>('number'),
              totalSantim: r.readNullable<int>('total_santim'),
              note: r.readNullable<String>('note'),
              actorName: r.readNullable<String>('actor_name'),
              locationId: r.read<String>('location_id'),
              occurredAt: r.read<DateTime>('occurred_at'),
              status: r.read<String>('status') == 'quarantined' ? SaleStatus.quarantined : SaleStatus.pending,
            ),
        ],
      );

  /// Money received on this phone, or null when it wasn't, or is forgotten.
  Future<CustomerPayment?> payment(String id) => _db.transaction(() async {
    final row = await (_db.select(_db.localCustomerPayments)..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final parts = await (_db.select(_db.localPayments)
          ..where((p) => p.customerPaymentId.equals(id))
          ..orderBy([(p) => OrderingTerm.asc(p.position)]))
        .get();
    return CustomerPayment(
      id: row.id,
      customerId: row.customerId,
      customerName: row.customerName,
      locationId: row.locationId,
      number: row.number,
      totalSantim: row.totalSantim,
      payments: [
        for (final p in parts)
          Payment(id: p.id, method: p.method, amountSantim: p.amountSantim, tenderedSantim: p.tenderedSantim, reference: p.reference),
      ],
      owedAfterSantim: row.owedAfterSantim,
      actorName: row.actorName,
      occurredAt: row.occurredAt,
      status: SaleStatus.values.byName(row.status),
    );
  });

  /// Drops payments made before [before], and entries held since then, as
  /// for sales (D-023); those not sent yet stay.
  Future<void> forgetBefore(DateTime before) => _db.transaction(() async {
    await (_db.delete(_db.localCustomerPayments)..where((p) => p.occurredAt.isSmallerThanValue(before) & p.status.equals('pending').not())).go();
    await (_db.delete(_db.localCustomerEntries)..where((e) => e.occurredAt.isSmallerThanValue(before) & e.status.equals('quarantined'))).go();
  });

  /// The customers of a business (`?`) with `owed`: the pulled balance and
  /// this phone's entries it doesn't include yet; `paid_at`: when they last paid.
  static const _owing = '''
SELECT c.*,
  COALESCE(b.balance_santim, 0) + COALESCE((SELECT SUM(e.amount_santim) FROM local_customer_entries e
    WHERE e.customer_id = c.id AND (e.status = 'pending'
      OR (e.status = 'confirmed' AND e.balance_version > COALESCE(b.version, 0)))), 0) AS owed,
  NULLIF(MAX(COALESCE(b.last_paid_at, 0), COALESCE((SELECT MAX(e.occurred_at) FROM local_customer_entries e
    WHERE e.customer_id = c.id AND e.kind = 'payment' AND e.status <> 'quarantined'), 0)), 0) AS paid_at
FROM cached_customers c
LEFT JOIN cached_customer_balances b ON b.customer_id = c.id
WHERE c.business_id = ?''';

  static Customer _customer(QueryRow r) => Customer(
    id: r.read<String>('id'),
    name: r.read<String>('name'),
    phone: r.readNullable<String>('phone'),
    note: r.readNullable<String>('note'),
    creditLimitSantim: r.readNullable<int>('credit_limit_santim'),
    archived: r.read<bool>('archived'),
    version: r.read<int>('version'),
    owedSantim: r.read<int>('owed'),
    lastPaidAt: r.readNullable<DateTime>('paid_at'),
  );
}

String _escape(String text) => text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
