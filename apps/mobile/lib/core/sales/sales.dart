import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../catalog/catalog.dart';
import '../db/app_database.dart';
import 'sale_math.dart';

/// How a sale is paid (slice 5 spec §3.1): recorded, not integrated (D-018).
const paymentMethods = ['cash', 'telebirr', 'cbe_birr', 'bank', 'other'];

/// Where a sale or return made on this phone stands.
enum SaleStatus {
  /// Not answered by the server yet.
  pending,
  recorded,

  /// The server holds it for the owner (slice 2 spec §4.3).
  quarantined,
}

@immutable
class Payment {
  const Payment({required this.id, required this.method, required this.amountSantim, this.tenderedSantim, this.reference});

  final String id;

  /// One of [paymentMethods].
  final String method;

  /// Always positive, also for money given back.
  final int amountSantim;

  /// Cash only: what the customer gave.
  final int? tenderedSantim;
  final String? reference;

  int get changeSantim => tenderedSantim == null ? 0 : tenderedSantim! - amountSantim;

  Map<String, Object?> toJson() => {
    'id': id,
    'method': method,
    'amountSantim': amountSantim,
    'tenderedSantim': ?tenderedSantim,
    'reference': ?reference,
  };

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: json['id'] as String,
    method: json['method'] as String,
    // The server answers money given back as negative.
    amountSantim: (json['amountSantim'] as int).abs(),
    tenderedSantim: json['tenderedSantim'] as int?,
    reference: json['reference'] as String?,
  );
}

/// A sold line, as it was on the phone that sold it (§4.1).
@immutable
class SaleLine {
  const SaleLine({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productUnitId,
    this.unitKey,
    this.unitName,
    required this.factorMilli,
    required this.quantityMilli,
    this.listPriceSantim,
    required this.priceSantim,
    this.priceReason,
    required this.taxRateBp,
    required this.amounts,
  });

  final String id;
  final String productId;
  final String productName;
  final String productUnitId;
  final String? unitKey;
  final String? unitName;
  final int factorMilli;
  final int quantityMilli;

  /// The price that was set; null when there was none.
  final int? listPriceSantim;
  final int priceSantim;
  final String? priceReason;
  final int taxRateBp;
  final LineAmounts amounts;

  /// The unit sold, for its label.
  ProductUnit get unit =>
      ProductUnit(id: productUnitId, key: unitKey, name: unitName, factorMilli: factorMilli, isBase: factorMilli == baseFactor);

  /// What can be given back of it.
  ReturnPart get sold => (quantityMilli: quantityMilli, totalSantim: amounts.totalSantim, taxSantim: amounts.taxSantim);

  Map<String, Object?> toJson() => {
    'id': id,
    'productId': productId,
    'productName': productName,
    'productUnitId': productUnitId,
    'unitKey': unitKey,
    'unitName': unitName,
    'factorMilli': factorMilli,
    'quantityMilli': quantityMilli,
    'listPriceSantim': listPriceSantim,
    'priceSantim': priceSantim,
    'priceReason': ?priceReason,
    'amountSantim': amounts.amountSantim,
    'discountSantim': amounts.discountSantim,
    'taxRateBp': taxRateBp,
    'taxSantim': amounts.taxSantim,
    'totalSantim': amounts.totalSantim,
  };

  factory SaleLine.fromJson(Map<String, dynamic> json) => SaleLine(
    id: json['id'] as String,
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    productUnitId: json['productUnitId'] as String,
    unitKey: json['unitKey'] as String?,
    unitName: json['unitName'] as String?,
    factorMilli: json['factorMilli'] as int,
    quantityMilli: json['quantityMilli'] as int,
    listPriceSantim: json['listPriceSantim'] as int?,
    priceSantim: json['priceSantim'] as int,
    priceReason: json['priceReason'] as String?,
    taxRateBp: json['taxRateBp'] as int,
    amounts: LineAmounts(
      amountSantim: json['amountSantim'] as int,
      discountSantim: json['discountSantim'] as int,
      taxSantim: json['taxSantim'] as int,
      totalSantim: json['totalSantim'] as int,
    ),
  );
}

/// Part of a sold line given back.
@immutable
class ReturnLine {
  const ReturnLine({
    required this.id,
    required this.saleLineId,
    required this.quantityMilli,
    required this.restock,
    required this.taxSantim,
    required this.totalSantim,
  });

  final String id;
  final String saleLineId;
  final int quantityMilli;

  /// Whether the goods went back to stock.
  final bool restock;
  final int taxSantim;
  final int totalSantim;

  Map<String, Object?> toJson() => {
    'id': id,
    'saleLineId': saleLineId,
    'quantityMilli': quantityMilli,
    'restock': restock,
    'taxSantim': taxSantim,
    'totalSantim': totalSantim,
  };

  factory ReturnLine.fromJson(Map<String, dynamic> json) => ReturnLine(
    id: json['id'] as String,
    saleLineId: json['saleLineId'] as String,
    quantityMilli: json['quantityMilli'] as int,
    restock: json['restock'] as bool,
    taxSantim: json['taxSantim'] as int,
    totalSantim: json['totalSantim'] as int,
  );
}

@immutable
class SaleReturn {
  const SaleReturn({
    required this.id,
    required this.saleId,
    required this.number,
    required this.reason,
    required this.taxSantim,
    required this.totalSantim,
    this.creditSantim = 0,
    this.actorName,
    required this.occurredAt,
    this.status = SaleStatus.recorded,
    required this.lines,
    required this.payments,
  });

  final String id;
  final String saleId;
  final String number;
  final String reason;
  final int taxSantim;
  final int totalSantim;

  /// The part taken off what the customer owes (slice 6 §4.5); the rest is [payments].
  final int creditSantim;
  final String? actorName;
  final DateTime occurredAt;
  final SaleStatus status;
  final List<ReturnLine> lines;
  final List<Payment> payments;

  factory SaleReturn.fromJson(Map<String, dynamic> json) => SaleReturn(
    id: json['id'] as String,
    saleId: json['saleId'] as String,
    number: json['number'] as String,
    reason: json['reason'] as String,
    taxSantim: json['taxSantim'] as int,
    totalSantim: json['totalSantim'] as int,
    creditSantim: json['creditSantim'] as int? ?? 0,
    actorName: json['actorName'] as String?,
    occurredAt: DateTime.parse(json['occurredAt'] as String),
    lines: [for (final l in json['lines'] as List) ReturnLine.fromJson(l as Map<String, dynamic>)],
    payments: [for (final p in json['payments'] as List) Payment.fromJson(p as Map<String, dynamic>)],
  );
}

/// A sale in a list.
@immutable
class SaleSummary {
  const SaleSummary({
    required this.id,
    required this.locationId,
    required this.number,
    required this.totalSantim,
    this.returnedSantim = 0,
    this.customerName,
    this.creditSantim = 0,
    required this.actorUserId,
    this.actorName,
    required this.occurredAt,
    this.status = SaleStatus.recorded,
  });

  final String id;
  final String locationId;
  final String number;
  final int totalSantim;

  /// Given back so far.
  final int returnedSantim;

  /// Null for a walk-in customer.
  final String? customerName;

  /// Left unpaid when it was sold.
  final int creditSantim;
  final String actorUserId;
  final String? actorName;
  final DateTime occurredAt;
  final SaleStatus status;

  SaleSummary copyWith({SaleStatus? status}) => SaleSummary(
    id: id,
    locationId: locationId,
    number: number,
    totalSantim: totalSantim,
    returnedSantim: returnedSantim,
    customerName: customerName,
    creditSantim: creditSantim,
    actorUserId: actorUserId,
    actorName: actorName,
    occurredAt: occurredAt,
    status: status ?? this.status,
  );

  factory SaleSummary.fromJson(Map<String, dynamic> json) => SaleSummary(
    id: json['id'] as String,
    locationId: json['locationId'] as String,
    number: json['number'] as String,
    totalSantim: json['totalSantim'] as int,
    returnedSantim: json['returnedSantim'] as int,
    customerName: json['customerName'] as String?,
    creditSantim: json['creditSantim'] as int? ?? 0,
    actorUserId: json['actorUserId'] as String,
    actorName: json['actorName'] as String?,
    occurredAt: DateTime.parse(json['occurredAt'] as String),
  );
}

/// One page of the server's sales (`GET /sales`).
typedef SalesPage = ({List<SaleSummary> sales, String? next});

/// This phone's sales and the server's as one list, newest first (§3.5).
/// The server's copy says what it recorded; more may have been given back
/// here than it knows. While there are older pages ([more]), this phone's
/// sales beyond the last one read wait for their place, but unsent ones show.
List<SaleSummary> mergeSales(List<SaleSummary> here, List<SaleSummary> server, {required bool more}) {
  final byId = {for (final s in server) s.id: s};
  final last = more && server.isNotEmpty ? server.last.occurredAt : null;
  for (final s in here) {
    final known = byId[s.id];
    if (known != null) {
      if (s.returnedSantim > known.returnedSantim) byId[s.id] = s.copyWith(status: SaleStatus.recorded);
    } else if (last == null || !s.occurredAt.isBefore(last) || s.status == SaleStatus.pending) {
      byId[s.id] = s;
    }
  }
  return byId.values.toList()
    ..sort((a, b) => a.occurredAt == b.occurredAt ? b.id.compareTo(a.id) : b.occurredAt.compareTo(a.occurredAt));
}

/// One sale from what this phone has ([here], and [returnsHere] made on it)
/// and what the server says; null when neither knows it.
Sale? mergeSale(Sale? here, List<SaleReturn> returnsHere, Sale? server) {
  final sale = server ?? here;
  if (sale == null) return null;
  final byId = {for (final r in returnsHere) r.id: r, for (final r in server?.returns ?? const <SaleReturn>[]) r.id: r};
  return sale.copyWith(
    returns: byId.values.toList()..sort((a, b) => a.occurredAt == b.occurredAt ? a.id.compareTo(b.id) : a.occurredAt.compareTo(b.occurredAt)),
  );
}

/// A completed sale with everything on its receipt, and its returns.
@immutable
class Sale {
  const Sale({
    required this.id,
    required this.locationId,
    required this.number,
    this.taxName,
    required this.taxIncluded,
    this.discountSantim = 0,
    this.discountReason,
    required this.taxSantim,
    required this.totalSantim,
    this.customerId,
    this.customerName,
    this.creditSantim = 0,
    required this.actorUserId,
    this.actorName,
    required this.occurredAt,
    this.status = SaleStatus.recorded,
    required this.lines,
    required this.payments,
    this.returns = const [],
  });

  final String id;
  final String locationId;
  final String number;
  final String? taxName;
  final bool taxIncluded;
  final int discountSantim;
  final String? discountReason;
  final int taxSantim;
  final int totalSantim;

  /// Null for a walk-in customer.
  final String? customerId;

  /// As it was when they bought.
  final String? customerName;

  /// Left unpaid (slice 6 §4.3); the rest is [payments].
  final int creditSantim;
  final String actorUserId;
  final String? actorName;
  final DateTime occurredAt;
  final SaleStatus status;
  final List<SaleLine> lines;
  final List<Payment> payments;
  final List<SaleReturn> returns;

  /// The lines before discount and added tax.
  int get amountSantim => lines.fold(0, (sum, l) => sum + l.amounts.amountSantim);
  int get creditedSantim => returns.fold(0, (sum, r) => sum + r.creditSantim);
  int get returnedSantim => returns.fold(0, (sum, r) => sum + r.totalSantim);

  /// What was given back of [lineId], returns the owner still has to review included.
  ReturnPart returnedOf(String lineId) {
    var back = nothingReturned;
    for (final l in returns.expand((r) => r.lines).where((l) => l.saleLineId == lineId)) {
      back = (
        quantityMilli: back.quantityMilli + l.quantityMilli,
        totalSantim: back.totalSantim + l.totalSantim,
        taxSantim: back.taxSantim + l.taxSantim,
      );
    }
    return back;
  }

  Sale copyWith({SaleStatus? status, List<SaleReturn>? returns}) => Sale(
    id: id,
    locationId: locationId,
    number: number,
    taxName: taxName,
    taxIncluded: taxIncluded,
    discountSantim: discountSantim,
    discountReason: discountReason,
    taxSantim: taxSantim,
    totalSantim: totalSantim,
    customerId: customerId,
    customerName: customerName,
    creditSantim: creditSantim,
    actorUserId: actorUserId,
    actorName: actorName,
    occurredAt: occurredAt,
    status: status ?? this.status,
    lines: lines,
    payments: payments,
    returns: returns ?? this.returns,
  );

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
    id: json['id'] as String,
    locationId: json['locationId'] as String,
    number: json['number'] as String,
    taxName: json['taxName'] as String?,
    taxIncluded: json['taxIncluded'] as bool,
    discountSantim: json['discountSantim'] as int,
    discountReason: json['discountReason'] as String?,
    taxSantim: json['taxSantim'] as int,
    totalSantim: json['totalSantim'] as int,
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    creditSantim: json['creditSantim'] as int? ?? 0,
    actorUserId: json['actorUserId'] as String,
    actorName: json['actorName'] as String?,
    occurredAt: DateTime.parse(json['occurredAt'] as String),
    lines: [for (final l in json['lines'] as List) SaleLine.fromJson(l as Map<String, dynamic>)],
    payments: [for (final p in json['payments'] as List) Payment.fromJson(p as Map<String, dynamic>)],
    returns: [for (final r in json['returns'] as List) SaleReturn.fromJson(r as Map<String, dynamic>)],
  );
}

/// Reads the sales and returns made on this phone (§8).
class SalesStore {
  SalesStore(this._db);

  final AppDatabase _db;

  /// Sales made here at [locationId], newest first: [actorId]'s only, when
  /// given; made from [from] until before [to]; with [number] in their number.
  Stream<List<SaleSummary>> watchSales(
    String businessId,
    String locationId, {
    String? actorId,
    DateTime? from,
    DateTime? to,
    String number = '',
  }) {
    final s = _db.localSales;
    final returned = subqueryExpression<int>(
      _db.selectOnly(_db.localReturns)
        ..addColumns([_db.localReturns.totalSantim.sum()])
        ..where(_db.localReturns.saleId.equalsExp(s.id)),
    );
    final select = _db.select(s).addColumns([returned])
      ..where(s.businessId.equals(businessId) & s.locationId.equals(locationId))
      ..orderBy([OrderingTerm.desc(s.occurredAt), OrderingTerm.desc(s.id)]);
    if (actorId != null) select.where(s.actorUserId.equals(actorId));
    if (from != null) select.where(s.occurredAt.isBiggerOrEqualValue(from));
    if (to != null) select.where(s.occurredAt.isSmallerThanValue(to));
    if (number.trim().isNotEmpty) select.where(s.number.contains(number.trim().toUpperCase()));
    return select.watch().map(
      (rows) => [
        for (final r in rows)
          if (r.readTable(s) case final row)
            SaleSummary(
              id: row.id,
              locationId: row.locationId,
              number: row.number,
              totalSantim: row.totalSantim,
              returnedSantim: r.read(returned) ?? 0,
              customerName: row.customerName,
              creditSantim: row.creditSantim,
              actorUserId: row.actorUserId,
              actorName: row.actorName,
              occurredAt: row.occurredAt,
              status: SaleStatus.values.byName(row.status),
            ),
      ],
    );
  }

  /// What was sold on this phone since [from], less what was given back on
  /// it since then: [actorId]'s only, when given (Home).
  Stream<int> watchSoldSince(String businessId, DateTime from, {String? actorId}) {
    final who = actorId == null ? '' : ' AND actor_user_id = ?3';
    return _db
        .customSelect(
          'SELECT (SELECT COALESCE(SUM(total_santim), 0) FROM local_sales WHERE business_id = ?1 AND occurred_at >= ?2$who) '
          '- (SELECT COALESCE(SUM(total_santim), 0) FROM local_returns WHERE business_id = ?1 AND occurred_at >= ?2$who) AS santim',
          variables: [Variable(businessId), Variable(from), if (actorId != null) Variable(actorId)],
          readsFrom: {_db.localSales, _db.localReturns},
        )
        .watchSingle()
        .map((r) => r.read<int>('santim'));
  }

  /// A sale made here with its returns made here; null for another phone's.
  Stream<Sale?> watchSale(String id) => _changes().asyncMap((_) => sale(id));

  Future<Sale?> sale(String id) => _db.transaction(() async {
    final row = await (_db.select(_db.localSales)..where((s) => s.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final lines = await (_db.select(_db.localSaleLines)
          ..where((l) => l.saleId.equals(id))
          ..orderBy([(l) => OrderingTerm.asc(l.position)]))
        .get();
    return Sale(
      id: row.id,
      locationId: row.locationId,
      number: row.number,
      taxName: row.taxName,
      taxIncluded: row.taxIncluded,
      discountSantim: row.discountSantim,
      discountReason: row.discountReason,
      taxSantim: row.taxSantim,
      totalSantim: row.totalSantim,
      customerId: row.customerId,
      customerName: row.customerName,
      creditSantim: row.creditSantim,
      actorUserId: row.actorUserId,
      actorName: row.actorName,
      occurredAt: row.occurredAt,
      status: SaleStatus.values.byName(row.status),
      lines: [
        for (final l in lines)
          SaleLine(
            id: l.id,
            productId: l.productId,
            productName: l.productName,
            productUnitId: l.productUnitId,
            unitKey: l.unitKey,
            unitName: l.unitName,
            factorMilli: l.factorMilli,
            quantityMilli: l.quantityMilli,
            listPriceSantim: l.listPriceSantim,
            priceSantim: l.priceSantim,
            priceReason: l.priceReason,
            taxRateBp: l.taxRateBp,
            amounts: LineAmounts(
              amountSantim: l.amountSantim,
              discountSantim: l.discountSantim,
              taxSantim: l.taxSantim,
              totalSantim: l.totalSantim,
            ),
          ),
      ],
      payments: await _payments(_db.localPayments.saleId.equals(id)),
      returns: await returnsOf(id),
    );
  });

  /// The returns of [saleId] made here, oldest first; the sale may be another phone's.
  Future<List<SaleReturn>> returnsOf(String saleId) async {
    final rows = await (_db.select(_db.localReturns)
          ..where((r) => r.saleId.equals(saleId))
          ..orderBy([(r) => OrderingTerm.asc(r.occurredAt), (r) => OrderingTerm.asc(r.id)]))
        .get();
    return [
      for (final r in rows)
        SaleReturn(
          id: r.id,
          saleId: r.saleId,
          number: r.number,
          reason: r.reason,
          taxSantim: r.taxSantim,
          totalSantim: r.totalSantim,
          creditSantim: r.creditSantim,
          actorName: r.actorName,
          occurredAt: r.occurredAt,
          status: SaleStatus.values.byName(r.status),
          lines: [
            for (final l in await (_db.select(_db.localReturnLines)..where((l) => l.returnId.equals(r.id))).get())
              ReturnLine(
                id: l.id,
                saleLineId: l.saleLineId,
                quantityMilli: l.quantityMilli,
                restock: l.restock,
                taxSantim: l.taxSantim,
                totalSantim: l.totalSantim,
              ),
          ],
          payments: await _payments(_db.localPayments.returnId.equals(r.id)),
        ),
    ];
  }

  /// The returns of [saleId] made here, again each time they change.
  Stream<List<SaleReturn>> watchReturnsOf(String saleId) => _changes().asyncMap((_) => returnsOf(saleId));

  /// Forgets sales and returns made before [before]. Those the server
  /// hasn't answered stay, and so does a sale with such a return.
  Future<void> forgetBefore(DateTime before) => _db.transaction(() async {
    final unsent = _db.selectOnly(_db.localReturns)
      ..addColumns([_db.localReturns.saleId])
      ..where(_db.localReturns.status.equals('pending'));
    await (_db.delete(_db.localSales)
          ..where((s) => s.occurredAt.isSmallerThanValue(before) & s.status.equals('pending').not() & s.id.isNotInQuery(unsent)))
        .go();
    await (_db.delete(_db.localReturns)..where((r) => r.occurredAt.isSmallerThanValue(before) & r.status.equals('pending').not())).go();
  });

  /// Now, and after every change to a sale or return.
  Stream<void> _changes() => _db.customSelect('SELECT 1', readsFrom: {_db.localSales, _db.localReturns}).watch();

  Future<List<Payment>> _payments(Expression<bool> where) async => [
    for (final p in await (_db.select(_db.localPayments)
          ..where((_) => where)
          ..orderBy([(p) => OrderingTerm.asc(p.position)]))
        .get())
      Payment(id: p.id, method: p.method, amountSantim: p.amountSantim, tenderedSantim: p.tenderedSantim, reference: p.reference),
  ];
}
