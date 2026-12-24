import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../catalog/catalog.dart';
import '../db/app_database.dart';
import 'sale_math.dart';

@immutable
class CartLine {
  const CartLine({
    required this.id,
    required this.product,
    required this.unit,
    required this.quantityMilli,
    this.typedPriceSantim,
    this.priceReason,
    this.seenPriceSantim,
  });

  final String id;
  final Product product;
  final ProductUnit unit;
  final int quantityMilli;

  /// The price typed for this sale; null: the price that is set.
  final int? typedPriceSantim;
  final String? priceReason;

  /// The set price the person last saw; null when there was none, or the price level changed.
  final int? seenPriceSantim;
}

/// The unfinished cart of one person at one location (slice 5 spec §3.2).
@immutable
class Cart {
  const Cart({
    required this.id,
    required this.priceLevelId,
    this.discountSantim = 0,
    this.discountReason,
    this.customerId,
    this.lines = const [],
  });

  final String id;
  final String priceLevelId;
  final int discountSantim;
  final String? discountReason;

  /// Who is buying, once chosen (slice 6 spec §3.1).
  final String? customerId;
  final List<CartLine> lines;
}

/// A cart line at today's prices.
@immutable
class PricedLine {
  const PricedLine({required this.line, required this.listPriceSantim, required this.taxRateBp});

  final CartLine line;

  /// The price that is set, at the cart's level and location; null for none.
  final int? listPriceSantim;
  final int taxRateBp;

  /// What is charged; null when none is set and none was typed.
  int? get priceSantim => line.typedPriceSantim ?? listPriceSantim;

  /// The price seen before it changed, when it did and nothing was typed (§3.2).
  int? get changedFrom {
    final seen = line.seenPriceSantim;
    return line.typedPriceSantim == null && seen != null && seen != listPriceSantim ? seen : null;
  }

  /// A set price that someone changed for this sale needs `sales.discount` (§4.3).
  bool get priceOverridden => listPriceSantim != null && line.typedPriceSantim != null && line.typedPriceSantim != listPriceSantim;
}

/// The largest amount the server takes (`sales.schemas.ts`).
const maxSantim = 10000000000000;

/// Why a cart can't be paid yet.
enum CartProblem {
  empty,
  missingPrice,
  discountTooLarge,
  amountTooLarge,

  /// It has a changed price or a discount, and the person may not give one (§4.3).
  notAllowed,
}

/// A cart with its amounts.
@immutable
class PricedCart {
  const PricedCart({required this.cart, required this.lines, required this.tax, required this.amounts});

  final Cart cart;
  final List<PricedLine> lines;
  final Tax? tax;

  /// Null while a line has no price, or the discount is more than the lines.
  final SaleAmounts? amounts;

  bool get missingPrice => lines.any((l) => l.priceSantim == null);
  bool get discountTooLarge => !missingPrice && amounts == null;
  bool get needsDiscountPermission => cart.discountSantim > 0 || lines.any((l) => l.priceOverridden);

  /// What must change before it's paid by someone who may give a discount, or not.
  CartProblem? problem({required bool mayDiscount}) {
    if (lines.isEmpty) return CartProblem.empty;
    if (missingPrice) return CartProblem.missingPrice;
    if (lines.any((l) => lineAmount(l.priceSantim!, l.line.quantityMilli) > maxSantim)) return CartProblem.amountTooLarge;
    if (discountTooLarge) return CartProblem.discountTooLarge;
    if (amountSantim > maxSantim || amounts!.totalSantim > maxSantim) return CartProblem.amountTooLarge;
    return needsDiscountPermission && !mayDiscount ? CartProblem.notAllowed : null;
  }

  /// Whether a set price changed and the person hasn't seen it (§3.2).
  bool get priceChanged => lines.any((l) => l.changedFrom != null);

  /// The lines before discount, those without a price left out.
  int get amountSantim => lines.fold(0, (sum, l) => sum + (l.priceSantim == null ? 0 : lineAmount(l.priceSantim!, l.line.quantityMilli)));
}

/// [cart] at the prices and tax that apply now at [locationId] (§4.2, §4.3).
PricedCart priceCart(Cart cart, {required PriceBook prices, required Tax? tax, required String locationId}) {
  final lines = [
    for (final l in cart.lines)
      PricedLine(
        line: l,
        listPriceSantim: prices.applies(l.unit.id, cart.priceLevelId, locationId),
        taxRateBp: tax == null || l.product.taxExempt ? 0 : tax.rateBp,
      ),
  ];
  return PricedCart(
    cart: cart,
    lines: lines,
    tax: tax,
    amounts: lines.any((l) => l.priceSantim == null)
        ? null
        : saleAmounts(
            lines: [for (final l in lines) (priceSantim: l.priceSantim!, quantityMilli: l.line.quantityMilli, taxRateBp: l.taxRateBp)],
            discountSantim: cart.discountSantim,
            taxIncluded: tax?.included ?? true,
          ),
  );
}

/// Keeps the carts on the phone, saved as they change (§3.2).
class CartStore {
  CartStore(this._db, this._catalog);

  final AppDatabase _db;
  final CatalogStore _catalog;

  /// [userId]'s cart at [locationId], or null when nothing was added yet.
  Stream<Cart?> watch(String locationId, String userId) => _db
      .customSelect('SELECT 1', readsFrom: {_db.carts, _db.cartLines, _db.cachedProducts, _db.cachedProductUnits})
      .watch()
      .asyncMap((_) => cart(locationId, userId));

  Future<Cart?> cart(String locationId, String userId) => _db.transaction(() async {
    final row = await _find(locationId, userId);
    if (row == null) return null;
    final lines = await (_db.select(_db.cartLines)
          ..where((l) => l.cartId.equals(row.id))
          ..orderBy([(l) => OrderingTerm.asc(l.position)]))
        .get();
    final rows = await (_db.select(_db.cachedProducts)..where((p) => p.id.isIn({for (final l in lines) l.productId}))).get();
    final products = {for (final p in await _catalog.withUnits(rows)) p.id: p};
    return Cart(
      id: row.id,
      priceLevelId: row.priceLevelId,
      discountSantim: row.discountSantim,
      discountReason: row.discountReason,
      customerId: row.customerId,
      lines: [
        for (final l in lines)
          if (products[l.productId] case final product?)
            if (product.units.where((u) => u.id == l.productUnitId).firstOrNull case final unit?)
              CartLine(
                id: l.id,
                product: product,
                unit: unit,
                quantityMilli: l.quantityMilli,
                typedPriceSantim: l.priceSantim,
                priceReason: l.priceReason,
                seenPriceSantim: l.seenPriceSantim,
              ),
      ],
    );
  });

  /// Adds [quantityMilli] of [unit] to the cart, to the line that already has it. [setPriceSantim] is the price set now, if any;
  /// [typedPriceSantim] one typed because there is none.
  Future<void> add(
    String businessId, {
    required String locationId,
    required String userId,
    required String priceLevelId,
    required Product product,
    required ProductUnit unit,
    int quantityMilli = baseFactor,
    int? setPriceSantim,
    int? typedPriceSantim,
  }) => _db.transaction(() async {
    final id = await _ensure(businessId, locationId, userId, priceLevelId);
    final lines = await (_db.select(_db.cartLines)..where((l) => l.cartId.equals(id))).get();
    final same = lines
        .where((l) => l.productUnitId == unit.id && (typedPriceSantim == null || l.priceSantim == typedPriceSantim))
        .firstOrNull;
    if (same != null) {
      await _line(same.id).write(CartLinesCompanion(quantityMilli: Value(same.quantityMilli + quantityMilli)));
      return;
    }
    await _db
        .into(_db.cartLines)
        .insert(
          CartLinesCompanion.insert(
            id: const Uuid().v7(),
            cartId: id,
            position: lines.fold(0, (last, l) => l.position >= last ? l.position + 1 : last),
            productId: product.id,
            productUnitId: unit.id,
            quantityMilli: quantityMilli,
            priceSantim: Value(typedPriceSantim),
            seenPriceSantim: Value(setPriceSantim),
          ),
        );
  });

  Future<void> setQuantity(String lineId, int quantityMilli) =>
      _line(lineId).write(CartLinesCompanion(quantityMilli: Value(quantityMilli)));

  /// Adds [milli] to the line's quantity, or takes it off, from what it is
  /// now: two quick taps count twice. Never to zero or less ([remove] does that).
  Future<void> changeQuantity(String lineId, int milli) => _db.transaction(() async {
    final row = await (_db.select(_db.cartLines)..where((l) => l.id.equals(lineId))).getSingleOrNull();
    if (row != null && row.quantityMilli + milli > 0) await setQuantity(lineId, row.quantityMilli + milli);
  });

  /// Sells the line in [unit] instead, at its own price.
  Future<void> setUnit(String lineId, ProductUnit unit, {int? setPriceSantim}) => _line(lineId).write(
    CartLinesCompanion(
      productUnitId: Value(unit.id),
      priceSantim: const Value(null),
      priceReason: const Value(null),
      seenPriceSantim: Value(setPriceSantim),
    ),
  );

  /// Charges [priceSantim] on the line for this sale; null: the price that is set.
  Future<void> setPrice(String lineId, int? priceSantim, {String? reason}) =>
      _line(lineId).write(CartLinesCompanion(priceSantim: Value(priceSantim), priceReason: Value(priceSantim == null ? null : reason)));

  /// The person saw that the set price is [setPriceSantim] now.
  Future<void> priceSeen(String lineId, int? setPriceSantim) =>
      _line(lineId).write(CartLinesCompanion(seenPriceSantim: Value(setPriceSantim)));

  /// Takes a line out. The last one takes the cart along, so its discount
  /// doesn't wait there for the next customer.
  Future<void> remove(String lineId) => _db.transaction(() async {
    final row = await (_db.select(_db.cartLines)..where((l) => l.id.equals(lineId))).getSingleOrNull();
    if (row == null) return;
    await (_db.delete(_db.cartLines)..where((l) => l.id.equals(lineId))).go();
    final left = await (_db.select(_db.cartLines)
          ..where((l) => l.cartId.equals(row.cartId))
          ..limit(1))
        .get();
    if (left.isEmpty) await clear(row.cartId);
  });

  Future<void> setDiscount(String cartId, int discountSantim, {String? reason}) => _cart(cartId).write(
    CartsCompanion(discountSantim: Value(discountSantim), discountReason: Value(discountSantim == 0 ? null : reason)),
  );

  /// Sells to [customerId]; null: a walk-in customer.
  Future<void> setCustomer(String cartId, String? customerId) => _cart(cartId).write(CartsCompanion(customerId: Value(customerId)));

  /// Sells at another price level. The person chose it, so no line says its price changed.
  Future<void> setPriceLevel(String cartId, String priceLevelId) => _db.transaction(() async {
    await _cart(cartId).write(CartsCompanion(priceLevelId: Value(priceLevelId)));
    await (_db.update(_db.cartLines)..where((l) => l.cartId.equals(cartId))).write(const CartLinesCompanion(seenPriceSantim: Value(null)));
  });

  Future<void> clear(String cartId) => (_db.delete(_db.carts)..where((c) => c.id.equals(cartId))).go();

  Future<CartRow?> _find(String locationId, String userId) =>
      (_db.select(_db.carts)..where((c) => c.locationId.equals(locationId) & c.userId.equals(userId))).getSingleOrNull();

  Future<String> _ensure(String businessId, String locationId, String userId, String priceLevelId) async {
    if (await _find(locationId, userId) case final row?) return row.id;
    final id = const Uuid().v7();
    await _db
        .into(_db.carts)
        .insert(
          CartsCompanion.insert(id: id, businessId: businessId, locationId: locationId, userId: userId, priceLevelId: priceLevelId),
        );
    return id;
  }

  UpdateStatement<$CartsTable, CartRow> _cart(String id) => _db.update(_db.carts)..where((c) => c.id.equals(id));
  UpdateStatement<$CartLinesTable, CartLineRow> _line(String id) => _db.update(_db.cartLines)..where((l) => l.id.equals(id));
}
