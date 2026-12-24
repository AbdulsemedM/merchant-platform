import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../api/models.dart';
import '../catalog/catalog.dart';
import '../customers/customers.dart';
import '../db/app_database.dart';
import '../sales/sale_math.dart';
import '../sales/sales.dart';
import '../stock/stock.dart';
import 'business_transport.dart';
import 'customer_sync.dart';
import 'entities.dart';
import 'payment_writes.dart';
import 'stock_sync.dart';

/// A line to sell, at [priceSantim] per [unit].
typedef SaleDraftLine = ({
  String id,
  Product product,
  ProductUnit unit,
  int quantityMilli,
  int? listPriceSantim,
  int priceSantim,
  String? priceReason,
  int taxRateBp,
});

/// A part of a sold line to give back.
typedef ReturnDraftLine = ({String id, SaleLine line, int quantityMilli, bool restock});

/// Completing sales and returns on the phone, online or not (slice 5 spec
/// §4, §8). Each is one transaction: the sale with its lines and payments,
/// its stock movements, its number, and the queued command. So the app
/// closing in the middle leaves all of it or nothing.
class SaleWrites {
  SaleWrites(this._db, this._queue);

  final AppDatabase _db;
  final OperationQueue _queue;

  /// Records a sale and empties [cartId]. [payments] and [creditSantim], what
  /// [customer] leaves unpaid, add up to its total (slice 6 spec §4.3). The
  /// caller makes [id] once per sale: completing it again changes nothing.
  /// Answers its number.
  Future<String> complete(
    String businessId, {
    required String id,
    required String actorId,
    String? actorName,
    required Location location,
    required String deviceCode,
    required String priceLevelId,
    required Tax? tax,
    required List<SaleDraftLine> lines,
    int discountSantim = 0,
    String? discountReason,
    required List<Payment> payments,
    Customer? customer,
    int creditSantim = 0,
    required DateTime occurredAt,
    String? cartId,
  }) => _db.transaction(() async {
    final done = await (_db.select(_db.localSales)..where((s) => s.id.equals(id))).getSingleOrNull();
    if (done != null) return done.number;

    final included = tax?.included ?? true;
    final amounts = saleAmounts(
      lines: [for (final l in lines) (priceSantim: l.priceSantim, quantityMilli: l.quantityMilli, taxRateBp: l.taxRateBp)],
      discountSantim: discountSantim,
      taxIncluded: included,
    );
    if (lines.isEmpty || amounts == null) throw ArgumentError('Not a sale: no lines, or a discount above them.');
    if (creditSantim < 0 || (creditSantim > 0 && customer == null)) throw ArgumentError('Only a known customer can owe.');
    checkPaid(payments, amounts.totalSantim - creditSantim);
    final sold = [
      for (final (i, l) in lines.indexed)
        SaleLine(
          id: l.id,
          productId: l.product.id,
          productName: l.product.name,
          productUnitId: l.unit.id,
          unitKey: l.unit.key,
          unitName: l.unit.key == null ? l.unit.name : null,
          factorMilli: l.unit.factorMilli,
          quantityMilli: l.quantityMilli,
          listPriceSantim: l.listPriceSantim,
          priceSantim: l.priceSantim,
          priceReason: l.priceReason,
          taxRateBp: l.taxRateBp,
          amounts: amounts.lines[i],
        ),
    ];

    final number = await nextNumber(_db, businessId, location, deviceCode);
    await _db
        .into(_db.localSales)
        .insert(
          LocalSalesCompanion.insert(
            id: id,
            businessId: businessId,
            locationId: location.id,
            number: number,
            priceLevelId: priceLevelId,
            taxName: Value(tax?.name),
            taxIncluded: included,
            discountSantim: discountSantim,
            discountReason: Value(discountReason),
            taxSantim: amounts.taxSantim,
            totalSantim: amounts.totalSantim,
            customerId: Value(customer?.id),
            customerName: Value(customer?.name),
            creditSantim: Value(creditSantim),
            actorUserId: actorId,
            actorName: Value(actorName),
            occurredAt: occurredAt,
          ),
        );
    for (final (i, l) in sold.indexed) {
      await _db
          .into(_db.localSaleLines)
          .insert(
            LocalSaleLinesCompanion.insert(
              id: l.id,
              saleId: id,
              position: i,
              productId: l.productId,
              productName: l.productName,
              productUnitId: l.productUnitId,
              unitKey: Value(l.unitKey),
              unitName: Value(l.unitName),
              factorMilli: l.factorMilli,
              quantityMilli: l.quantityMilli,
              listPriceSantim: Value(l.listPriceSantim),
              priceSantim: l.priceSantim,
              priceReason: Value(l.priceReason),
              amountSantim: l.amounts.amountSantim,
              discountSantim: l.amounts.discountSantim,
              taxRateBp: l.taxRateBp,
              taxSantim: l.amounts.taxSantim,
              totalSantim: l.amounts.totalSantim,
            ),
          );
      await _move(businessId, location.id, l, id: l.id, kind: 'sale', quantityMilli: l.quantityMilli, actorId: actorId, occurredAt: occurredAt);
    }
    await savePayments(_db, payments, saleId: id);
    // Also when nothing is owed: their history shows all they bought (§4.2).
    if (customer != null) {
      await saveCustomerEntry(
        _db,
        businessId,
        id: id,
        customerId: customer.id,
        locationId: location.id,
        kind: 'sale',
        amountSantim: creditSantim,
        number: number,
        totalSantim: amounts.totalSantim,
        actorId: actorId,
        actorName: actorName,
        occurredAt: occurredAt,
      );
    }
    if (cartId != null) await (_db.delete(_db.carts)..where((c) => c.id.equals(cartId))).go();

    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.sales,
        id: id,
        data: {
          'id': id,
          'locationId': location.id,
          'number': number,
          'priceLevelId': priceLevelId,
          'taxName': tax?.name,
          'taxIncluded': included,
          'discountSantim': discountSantim,
          'discountReason': ?discountReason,
          'taxSantim': amounts.taxSantim,
          'totalSantim': amounts.totalSantim,
          if (customer != null) ...{'customerId': customer.id, 'customerName': customer.name, 'creditSantim': creditSantim},
          'lines': [for (final l in sold) l.toJson()],
          'payments': [for (final p in payments) p.toJson()],
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          productsKey: {for (final l in sold) l.productId}.toList(),
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
    return number;
  });

  /// Records goods given back from [sale], and the money for them (§4.6).
  /// [creditSantim] of it is taken off what the customer owes, the rest is
  /// [payments] (slice 6 spec §4.5). [sale] carries the returns this phone
  /// knows of. Answers its number.
  Future<String> giveBack(
    String businessId, {
    required String id,
    required String actorId,
    String? actorName,
    required Sale sale,
    required Location location,
    required String deviceCode,
    required List<ReturnDraftLine> lines,
    required String reason,
    required List<Payment> payments,
    int creditSantim = 0,
    required DateTime occurredAt,
  }) => _db.transaction(() async {
    final done = await (_db.select(_db.localReturns)..where((r) => r.id.equals(id))).getSingleOrNull();
    if (done != null) return done.number;

    final back = [
      for (final l in lines)
        if (returnAmounts(l.line.sold, sale.returnedOf(l.line.id), l.quantityMilli) case final amounts)
          ReturnLine(
            id: l.id,
            saleLineId: l.line.id,
            quantityMilli: l.quantityMilli,
            restock: l.restock,
            taxSantim: amounts.taxSantim,
            totalSantim: amounts.totalSantim,
          ),
    ];
    if (back.isEmpty || lines.any((l) => sale.returnedOf(l.line.id).quantityMilli + l.quantityMilli > l.line.quantityMilli)) {
      throw ArgumentError('Not a return: no lines, or more than was sold.');
    }
    final total = back.fold(0, (sum, l) => sum + l.totalSantim);
    final tax = back.fold(0, (sum, l) => sum + l.taxSantim);
    if (creditSantim < 0 || (creditSantim > 0 && sale.customerId == null)) throw ArgumentError('Only a known customer can owe.');
    checkPaid(payments, total - creditSantim);

    final number = await nextNumber(_db, businessId, location, deviceCode);
    await _db
        .into(_db.localReturns)
        .insert(
          LocalReturnsCompanion.insert(
            id: id,
            businessId: businessId,
            saleId: sale.id,
            locationId: location.id,
            number: number,
            reason: reason,
            taxSantim: tax,
            totalSantim: total,
            creditSantim: Value(creditSantim),
            actorUserId: actorId,
            actorName: Value(actorName),
            occurredAt: occurredAt,
          ),
        );
    for (final (i, l) in back.indexed) {
      await _db
          .into(_db.localReturnLines)
          .insert(
            LocalReturnLinesCompanion.insert(
              id: l.id,
              returnId: id,
              saleLineId: l.saleLineId,
              quantityMilli: l.quantityMilli,
              restock: l.restock,
              taxSantim: l.taxSantim,
              totalSantim: l.totalSantim,
            ),
          );
      if (l.restock) {
        await _move(businessId, location.id, lines[i].line, id: l.id, kind: 'return', quantityMilli: l.quantityMilli, actorId: actorId, occurredAt: occurredAt);
      }
    }
    await savePayments(_db, payments, returnId: id);
    if (sale.customerId case final customerId?) {
      await saveCustomerEntry(
        _db,
        businessId,
        id: id,
        customerId: customerId,
        locationId: location.id,
        kind: 'return',
        amountSantim: -creditSantim,
        number: number,
        totalSantim: total,
        actorId: actorId,
        actorName: actorName,
        occurredAt: occurredAt,
      );
    }

    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.saleReturns,
        id: id,
        data: {
          'id': id,
          'saleId': sale.id,
          'locationId': location.id,
          'number': number,
          'reason': reason,
          'taxSantim': tax,
          'totalSantim': total,
          if (sale.customerId != null) 'creditSantim': creditSantim,
          'lines': [for (final l in back) l.toJson()],
          'payments': [for (final p in payments) p.toJson()],
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
    return number;
  });

  /// Undoes a sale or return the server refused and the person discarded
  /// from the sync screen. Its number isn't used again.
  Future<void> undo(SyncOperation operation) async {
    final id = operation.entityId;
    switch (operation.entityName) {
      case SyncedEntity.sales:
        await _forgetMovements(_saleMovements(_db, id));
        await forgetCustomerEntry(_db, id);
        await (_db.delete(_db.localSales)..where((s) => s.id.equals(id))).go();
      case SyncedEntity.saleReturns:
        await _forgetMovements(_returnMovements(_db, id));
        await forgetCustomerEntry(_db, id);
        await (_db.delete(_db.localReturns)..where((r) => r.id.equals(id))).go();
      default:
    }
  }

  Future<void> _forgetMovements(BaseSelectStatement<Object?> ids) =>
      (_db.delete(_db.stockMovements)..where((m) => m.id.isInQuery(ids) & m.status.equals('pending'))).go();

  Future<void> _move(
    String businessId,
    String locationId,
    SaleLine line, {
    required String id,
    required String kind,
    required int quantityMilli,
    required String actorId,
    required DateTime occurredAt,
  }) async {
    final base = toBaseMilli(quantityMilli, line.factorMilli);
    if (base == null) throw ArgumentError('A quantity finer than a thousandth of the base unit.');
    await _db
        .into(_db.stockMovements)
        .insert(
          StockMovementsCompanion.insert(
            id: id,
            businessId: businessId,
            locationId: locationId,
            productId: line.productId,
            kind: kind,
            quantityMilli: kind == 'sale' ? -base : base,
            productUnitId: line.productUnitId,
            factorMilli: line.factorMilli,
            enteredMilli: quantityMilli,
            actorUserId: actorId,
            occurredAt: occurredAt,
          ),
        );
  }
}

/// The ids of a sale's movements: its lines'.
BaseSelectStatement<Object?> _saleMovements(AppDatabase db, String saleId) => db.selectOnly(db.localSaleLines)
  ..addColumns([db.localSaleLines.id])
  ..where(db.localSaleLines.saleId.equals(saleId));

/// The ids of a return's movements: those of its lines that went back to stock.
BaseSelectStatement<Object?> _returnMovements(AppDatabase db, String returnId) => db.selectOnly(db.localReturnLines)
  ..addColumns([db.localReturnLines.id])
  ..where(db.localReturnLines.returnId.equals(returnId));

/// The server's answer to a sale or a return: `{ movements: [...],
/// balances: [...], customer }` with the record, or a quarantine.
class SaleCommandsAdapter extends SyncEntityAdapter {
  const SaleCommandsAdapter.sales(this._db) : _isSale = true;
  const SaleCommandsAdapter.returns(this._db) : _isSale = false;

  final AppDatabase _db;
  final bool _isSale;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {}

  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final id = acknowledgement.entityId;
    Future<void> settle(String status) async {
      if (_isSale) {
        await (_db.update(_db.localSales)..where((s) => s.id.equals(id))).write(LocalSalesCompanion(status: Value(status)));
      } else {
        await (_db.update(_db.localReturns)..where((r) => r.id.equals(id))).write(LocalReturnsCompanion(status: Value(status)));
      }
    }

    await settleCustomerEntry(_db, acknowledgement, id);
    if (isQuarantined(acknowledgement.response)) {
      final ids = _isSale ? _saleMovements(_db, id) : _returnMovements(_db, id);
      await (_db.update(_db.stockMovements)..where((m) => m.id.isInQuery(ids))).write(
        const StockMovementsCompanion(status: Value('quarantined')),
      );
      await settle('quarantined');
      return;
    }
    await settle('recorded');
    final body = acknowledgement.response.body;
    if (body is! Map<String, Object?>) return;
    for (final raw in (body['movements'] as List<Object?>?) ?? const []) {
      final m = raw! as Map<String, Object?>;
      await (_db.update(_db.stockMovements)..where((r) => r.id.equals(m['id']! as String))).write(
        StockMovementsCompanion(status: const Value('confirmed'), balanceVersion: Value(m['balanceVersion']! as int)),
      );
    }
    for (final raw in (body['balances'] as List<Object?>?) ?? const []) {
      await storeBalance(_db, acknowledgement.accountId, raw! as Map<String, Object?>);
    }
  }
}
