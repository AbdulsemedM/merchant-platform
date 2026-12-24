import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../catalog/catalog.dart';
import '../catalog/name_search.dart';
import '../db/app_database.dart';

/// Adjustment reasons (slice 4 spec §3.2): which ones take stock out, which bring it in.
const reasonsOut = ['damaged', 'expired', 'lost', 'own_use', 'correction', 'other'];
const reasonsIn = ['found', 'correction', 'other'];

/// What the Stock screen shows (§3.4).
enum StockFilter { all, negative, low }

/// A product's stock at one location, as this phone knows it.
@immutable
class StockLine {
  const StockLine({required this.product, required this.quantityMilli, required this.hasStock, this.lowStockMilli});

  final Product product;

  /// The pulled balance plus this phone's movements it doesn't include yet.
  final int quantityMilli;

  /// Whether the product has any movement at the location (here or on the server).
  final bool hasStock;
  final int? lowStockMilli;

  bool get isNegative => quantityMilli < 0;
  bool get isLow => !isNegative && lowStockMilli != null && quantityMilli <= lowStockMilli!;
}

/// A movement, from the server's history or made on this phone.
@immutable
class StockMove {
  const StockMove({
    required this.id,
    required this.kind,
    this.reason,
    required this.quantityMilli,
    required this.productUnitId,
    this.unitKey,
    this.unitName,
    required this.factorMilli,
    required this.enteredMilli,
    this.note,
    this.actorName,
    this.countId,
    this.balanceMilli,
    required this.occurredAt,
    this.waiting = false,
  });

  final String id;
  final String kind;
  final String? reason;
  final int quantityMilli;
  final String productUnitId;
  final String? unitKey;
  final String? unitName;
  final int factorMilli;
  final int enteredMilli;
  final String? note;
  final String? actorName;

  /// The count a `count` movement came from.
  final String? countId;

  /// The balance after it, from the server; the phone works out its own ([balancesAfter]).
  final int? balanceMilli;
  final DateTime occurredAt;

  /// Made here and not yet in the server's balance.
  final bool waiting;

  /// The unit as typed, for [unitLabel].
  ProductUnit get unit =>
      ProductUnit(id: productUnitId, key: unitKey, name: unitName, factorMilli: factorMilli, isBase: factorMilli == baseFactor);

  factory StockMove.fromJson(Map<String, dynamic> json) => StockMove(
    id: json['id'] as String,
    kind: json['kind'] as String,
    reason: json['reason'] as String?,
    quantityMilli: json['quantityMilli'] as int,
    productUnitId: json['productUnitId'] as String,
    unitKey: json['unitKey'] as String?,
    unitName: json['unitName'] as String?,
    factorMilli: json['factorMilli'] as int,
    enteredMilli: json['enteredMilli'] as int,
    note: json['note'] as String?,
    actorName: json['actorName'] as String?,
    countId: json['countId'] as String?,
    balanceMilli: json['balanceMilli'] as int?,
    occurredAt: DateTime.parse(json['occurredAt'] as String),
  );
}

/// The balance after each of [waiting] (this phone's movements, newest
/// first), counting back from [quantityMilli], the balance shown now.
List<int> balancesAfter(int quantityMilli, List<StockMove> waiting) {
  final result = <int>[];
  var after = quantityMilli;
  for (final m in waiting) {
    result.add(after);
    after -= m.quantityMilli;
  }
  return result;
}

/// One page of a product's history at a location (`GET /stock/movements`).
typedef StockHistoryPage = ({List<StockMove> movements, String? next});

/// Reads stock from the phone's copy.
class StockStore {
  StockStore(this._db, this._catalog);

  final AppDatabase _db;
  final CatalogStore _catalog;

  /// The products of [businessId] with their stock at [locationId]: active
  /// ones, and archived ones still holding stock. Names starting with
  /// [query] first; at most [limit]. [withoutStock]: only active products
  /// with no movement there yet (opening stock, §3.1). [activeOnly]: no
  /// archived products, for selling.
  Stream<List<StockLine>> watchLines(
    String businessId,
    String locationId, {
    String query = '',
    String? categoryId,
    StockFilter filter = StockFilter.all,
    bool withoutStock = false,
    bool activeOnly = false,
    int? limit,
  }) {
    final q = normalizeName(query);
    final code = query.trim().toUpperCase();
    final where = <String>[];
    final vars = <Variable<Object>>[Variable(locationId), Variable(businessId)];
    if (categoryId != null) {
      where.add('category_id = ?');
      vars.add(Variable(categoryId));
    }
    if (q.isNotEmpty) {
      where.add(r"(name_norm LIKE ? ESCAPE '\' OR code LIKE ? ESCAPE '\')");
      vars
        ..add(Variable('%${_escape(q)}%'))
        ..add(Variable('${_escape(code)}%'));
    }
    where.add(
      withoutStock
          ? 'archived = 0 AND NOT has_stock'
          : activeOnly
          ? 'archived = 0'
          : '(archived = 0 OR qty <> 0)',
    );
    switch (filter) {
      case StockFilter.all:
        break;
      case StockFilter.negative:
        where.add('qty < 0');
      case StockFilter.low:
        where.add('low_stock_milli IS NOT NULL AND qty >= 0 AND qty <= low_stock_milli');
    }
    final order = [if (q.isNotEmpty) r"(name_norm LIKE ? ESCAPE '\') DESC", 'name_norm ASC'];
    if (q.isNotEmpty) vars.add(Variable('${_escape(q)}%'));
    final sql = '${_linesSql()} WHERE ${where.join(' AND ')} ORDER BY ${order.join(', ')}${limit != null ? ' LIMIT $limit' : ''}';
    return _db
        .customSelect(
          sql,
          variables: vars,
          readsFrom: {_db.cachedProducts, _db.cachedProductUnits, _db.cachedStockBalances, _db.stockMovements},
        )
        .watch()
        .asyncMap(_toLines);
  }

  /// One product's stock at [locationId].
  Stream<StockLine?> watchLine(String businessId, String locationId, String productId) => _db
      .customSelect(
        '${_linesSql()} WHERE id = ?',
        variables: [Variable(locationId), Variable(businessId), Variable(productId)],
        readsFrom: {_db.cachedProducts, _db.cachedProductUnits, _db.cachedStockBalances, _db.stockMovements},
      )
      .watch()
      .asyncMap(_toLines)
      .map((lines) => lines.firstOrNull);

  /// How many active products a count of [categoryId] (or of all) covers.
  Future<int> countable(String businessId, {String? categoryId}) async {
    final p = _db.cachedProducts;
    final n = p.id.count();
    return (_db.selectOnly(p)
          ..addColumns([n])
          ..where(
            p.businessId.equals(businessId) &
                p.archived.equals(false) &
                (categoryId == null ? const Constant(true) : p.categoryId.equals(categoryId)),
          ))
        .map((r) => r.read(n)!)
        .getSingle();
  }

  /// How many products are below zero and how many are low at [locationId] (Home, §3.4).
  Stream<({int negative, int low})> watchFlags(String businessId, String locationId) => _db
      .customSelect(
        'SELECT '
        'COALESCE(SUM(CASE WHEN qty < 0 THEN 1 ELSE 0 END), 0) AS negative, '
        'COALESCE(SUM(CASE WHEN low_stock_milli IS NOT NULL AND qty >= 0 AND qty <= low_stock_milli THEN 1 ELSE 0 END), 0) AS low '
        'FROM (${_linesSql()}) WHERE (archived = 0 OR qty <> 0)',
        variables: [Variable(locationId), Variable(businessId)],
        readsFrom: {_db.cachedProducts, _db.cachedStockBalances, _db.stockMovements},
      )
      .watchSingle()
      .map((r) => (negative: r.read<int>('negative'), low: r.read<int>('low')));

  /// This phone's movements of [productId] at [locationId] that the pulled
  /// balance doesn't include yet, newest first (history, §3.5).
  Stream<List<StockMove>> watchWaiting(String locationId, String productId) => _db
      .customSelect(
        'SELECT m.*, u.unit_key, u.name AS unit_name FROM stock_movements m '
        'LEFT JOIN cached_product_units u ON u.id = m.product_unit_id '
        'LEFT JOIN cached_stock_balances b ON b.location_id = m.location_id AND b.product_id = m.product_id '
        "WHERE m.location_id = ? AND m.product_id = ? AND (m.status = 'pending' "
        "OR (m.status = 'confirmed' AND m.balance_version > COALESCE(b.version, 0))) "
        'ORDER BY m.occurred_at DESC, m.id DESC',
        variables: [Variable(locationId), Variable(productId)],
        readsFrom: {_db.stockMovements, _db.cachedStockBalances, _db.cachedProductUnits},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            StockMove(
              id: r.read<String>('id'),
              kind: r.read<String>('kind'),
              reason: r.readNullable<String>('reason'),
              quantityMilli: r.read<int>('quantity_milli'),
              productUnitId: r.read<String>('product_unit_id'),
              unitKey: r.readNullable<String>('unit_key'),
              unitName: r.readNullable<String>('unit_name'),
              factorMilli: r.read<int>('factor_milli'),
              enteredMilli: r.read<int>('entered_milli'),
              note: r.readNullable<String>('note'),
              countId: r.readNullable<String>('count_id'),
              occurredAt: r.read<DateTime>('occurred_at'),
              waiting: true,
            ),
        ],
      );

  /// Products and their stock at a location (`?1`) in a business (`?2`):
  /// `qty` is the pulled balance plus this phone's movements it doesn't
  /// include yet (spec §8); `has_stock` whether the product has any movement there.
  String _linesSql() => '''
SELECT * FROM (
  SELECT p.*,
    COALESCE(b.quantity_milli, 0) + COALESCE((SELECT SUM(m.quantity_milli) FROM stock_movements m
      WHERE m.location_id = ?1 AND m.product_id = p.id AND (m.status = 'pending'
        OR (m.status = 'confirmed' AND m.balance_version > COALESCE(b.version, 0)))), 0) AS qty,
    (b.version IS NOT NULL OR EXISTS (SELECT 1 FROM stock_movements m
      WHERE m.location_id = ?1 AND m.product_id = p.id AND m.status IN ('pending', 'confirmed'))) AS has_stock
  FROM cached_products p
  LEFT JOIN cached_stock_balances b ON b.product_id = p.id AND b.location_id = ?1
  WHERE p.business_id = ?2
)''';

  Future<List<StockLine>> _toLines(List<QueryRow> rows) async {
    final products = await _catalog.withUnits([for (final r in rows) _db.cachedProducts.map(r.data)]);
    return [
      for (final (i, r) in rows.indexed)
        StockLine(
          product: products[i],
          quantityMilli: r.read<int>('qty'),
          hasStock: r.read<bool>('has_stock'),
          lowStockMilli: r.readNullable<int>('low_stock_milli'),
        ),
    ];
  }
}

/// "2 carton 6 bottle": [milli] split into the largest active unit that
/// fits and the base unit, or null when no larger unit fits.
List<(ProductUnit, int)>? splitIntoUnits(int milli, Product product) {
  final larger = [
    for (final u in product.activeUnits)
      if (!u.isBase && u.factorMilli > baseFactor && u.factorMilli <= milli.abs()) u,
  ]..sort((a, b) => b.factorMilli.compareTo(a.factorMilli));
  if (larger.isEmpty) return null;
  final big = larger.first;
  final abs = milli.abs();
  final count = abs ~/ big.factorMilli;
  final rest = abs - count * big.factorMilli;
  final sign = milli < 0 ? -1 : 1;
  return [(big, sign * count * baseFactor), if (rest != 0) (product.baseUnit, sign * rest)];
}

/// Thousandths of the base unit for [enteredMilli] of a unit of [factorMilli]
/// thousandths (2.5 cartons of 12 → 30 000), or null when finer than a
/// thousandth of the base unit, which the server refuses.
int? toBaseMilli(int enteredMilli, int factorMilli) {
  final product = enteredMilli * factorMilli;
  return product % baseFactor == 0 ? product ~/ baseFactor : null;
}

String _escape(String text) => text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
