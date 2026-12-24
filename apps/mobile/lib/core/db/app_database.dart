import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// The app's SQLite database (ADR 0001: the local DB is the UI's source of
// truth). Slice 1 adds a read-only copy of what the server says about the
// people signed in on this phone: their businesses, each business's
// locations, and each person's access there (slice 1 spec §8). It lets the
// switcher, permission checks and location pickers work offline. Slice 2
// shares this database with synclane's storage (synclane_* tables), so a
// local write and its queued operation commit together. From slice 2 the
// locations and the business rows are synced copies (sync adapters write
// them; the location form writes them offline). Slice 3 adds the catalog,
// synced the same way. Slice 4 adds stock: the server's balances, pulled,
// and the movements made on this phone, pushed as commands. Slice 5 adds the
// carts, and the sales and returns made on this phone. Slice 6 adds the
// customers, what they owe, and the money received from them here.

/// Businesses someone on this phone belongs to.
@DataClassName('BusinessRow')
class CachedBusinesses extends Table {
  @override
  String get tableName => 'cached_businesses';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();

  /// Locations may have their own prices (schema 4, slice 3 spec §4.5).
  BoolColumn get pricesPerLocation => boolean().withDefault(const Constant(false))();

  /// The business's sales tax, if any: its name, its rate in basis points
  /// (15% = 1500), and whether prices include it (schema 4, §4.11).
  TextColumn get taxName => text().nullable()();
  IntColumn get taxRateBp => integer().nullable()();
  BoolColumn get taxIncluded => boolean().withDefault(const Constant(true))();

  /// On receipts when set (schema 7, slice 5 spec §3.4).
  TextColumn get city => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get tin => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Which person on this phone belongs to which business, in the server's order.
@DataClassName('MembershipRow')
class CachedMemberships extends Table {
  @override
  String get tableName => 'cached_memberships';

  TextColumn get userId => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {userId, businessId};
}

/// A person's roles and permissions in a business (GET /businesses/:bid/access).
@DataClassName('AccessRow')
class CachedAccess extends Table {
  @override
  String get tableName => 'cached_access';

  TextColumn get userId => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get membershipId => text()();
  TextColumn get businessWideRole => text().nullable()();
  TextColumn get deviceCode => text()();

  /// `{locationId: [permission, …]}` as JSON. Always replaced whole, never queried inside.
  TextColumn get permissionsByLocation => text()();

  /// The business's lock time when this was fetched (added in schema 2).
  IntColumn get lockAfterMinutes => integer().withDefault(const Constant(5))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId, businessId};
}

@DataClassName('LocationRow')
@TableIndex(name: 'cached_locations_business', columns: {#businessId})
class CachedLocations extends Table {
  @override
  String get tableName => 'cached_locations';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get name => text()();
  TextColumn get code => text()();
  BoolColumn get canSell => boolean()();
  BoolColumn get active => boolean()();

  /// The server's version; 0 for a location added on this phone and not sent yet.
  IntColumn get version => integer()();

  /// The server's order. Locations added on this phone go last.
  IntColumn get position => integer()();

  /// Set while a full resync runs (schema 3): rows the server no longer
  /// sends are deleted when it finishes.
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---- Catalog (schema 4, slice 3 spec §8) ----
//
// Synced copies of the business's catalog. The app writes them and queues
// the change in one transaction; sync adapters write what the server sends.
// `version` is the server's, 0 for a record made here and not sent yet.
// `stale` marks rows during a full resync, as for locations.

@DataClassName('CategoryRow')
class CachedCategories extends Table {
  @override
  String get tableName => 'cached_categories';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProductRow')
@TableIndex(name: 'cached_products_search', columns: {#businessId, #nameNorm})
class CachedProducts extends Table {
  @override
  String get tableName => 'cached_products';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// [name] normalized for search (`normalizeName`, §4.8).
  TextColumn get nameNorm => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get code => text().nullable()();
  BoolColumn get taxExempt => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  /// Low stock at or below this, in thousandths of the base unit (schema 5, slice 4 §3.4).
  IntColumn get lowStockMilli => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A product's units, written with their product: they share its version.
@DataClassName('ProductUnitRow')
@TableIndex(name: 'cached_product_units_product', columns: {#productId})
class CachedProductUnits extends Table {
  @override
  String get tableName => 'cached_product_units';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get productId => text().references(CachedProducts, #id, onDelete: KeyAction.cascade)();

  /// A unit from the app's list (`carton`), or null with [name] set.
  TextColumn get unitKey => text().nullable()();
  TextColumn get name => text().nullable()();

  /// Thousandths of the base unit per unit (ADR 0002): 1000 for the base unit.
  IntColumn get factorMilli => integer()();
  BoolColumn get isBase => boolean()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PriceLevelRow')
class CachedPriceLevels extends Table {
  @override
  String get tableName => 'cached_price_levels';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();

  /// `retail` or `wholesale` until renamed, shown in each person's language.
  TextColumn get levelKey => text().nullable()();
  TextColumn get name => text().nullable()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One price per unit, level and location (null: the business price). The
/// id is derived from those three (`priceId`).
@DataClassName('PriceRow')
@TableIndex(name: 'cached_prices_unit', columns: {#productUnitId})
class CachedPrices extends Table {
  @override
  String get tableName => 'cached_prices';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get productUnitId => text()();
  TextColumn get priceLevelId => text()();
  TextColumn get locationId => text().nullable()();

  /// Santim (ADR 0002); null when cleared.
  IntColumn get priceSantim => integer().nullable()();
  IntColumn get version => integer()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---- Stock (schema 5, slice 4 spec §8) ----

/// The server's balance of a product at a location, as last pulled or
/// answered. [version] rises by one with each movement the server applies.
@DataClassName('StockBalanceRow')
class CachedStockBalances extends Table {
  @override
  String get tableName => 'cached_stock_balances';

  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get locationId => text()();
  TextColumn get productId => text()();

  /// Thousandths of the base unit; may be below zero (D-021).
  IntColumn get quantityMilli => integer()();
  IntColumn get version => integer()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {locationId, productId};
}

/// Stock movements made on this phone, kept until the pulled balance
/// includes them. The balance shown is the pulled one plus the movements
/// it doesn't include yet: [status] `pending`, or `confirmed` with a
/// [balanceVersion] above the pulled version. `quarantined` (the server
/// held it for the owner) and `refused` ones count for nothing.
@DataClassName('StockMovementRow')
@TableIndex(name: 'stock_movements_product', columns: {#locationId, #productId})
class StockMovements extends Table {
  @override
  String get tableName => 'stock_movements';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get locationId => text()();
  TextColumn get productId => text()();

  /// `opening`, `adjustment`, `count`, `sale` or `return`.
  TextColumn get kind => text()();
  TextColumn get reason => text().nullable()();

  /// Signed thousandths of the base unit: in is positive.
  IntColumn get quantityMilli => integer()();
  TextColumn get productUnitId => text()();
  IntColumn get factorMilli => integer()();
  IntColumn get enteredMilli => integer()();
  IntColumn get unitCostSantim => integer().nullable()();
  TextColumn get note => text().nullable()();

  /// The count this difference came from; the count's operation carries it.
  TextColumn get countId => text().nullable()();
  TextColumn get actorUserId => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get balanceVersion => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---- Sales (schema 6, slice 5 spec §8) ----

/// The unfinished cart of one person at one location (§3.2).
@DataClassName('CartRow')
class Carts extends Table {
  @override
  String get tableName => 'carts';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get locationId => text()();
  TextColumn get userId => text()();
  TextColumn get priceLevelId => text()();
  IntColumn get discountSantim => integer().withDefault(const Constant(0))();
  TextColumn get discountReason => text().nullable()();

  /// Who is buying, once chosen (schema 8, slice 6 §3.1).
  TextColumn get customerId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {locationId, userId},
  ];
}

@DataClassName('CartLineRow')
@TableIndex(name: 'cart_lines_cart', columns: {#cartId})
class CartLines extends Table {
  @override
  String get tableName => 'cart_lines';

  TextColumn get id => text()();
  TextColumn get cartId => text().references(Carts, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get productId => text()();
  TextColumn get productUnitId => text()();

  /// Thousandths of the unit.
  IntColumn get quantityMilli => integer()();

  /// The price typed for this sale; null: the price that is set.
  IntColumn get priceSantim => integer().nullable()();
  TextColumn get priceReason => text().nullable()();

  /// The set price the person last saw, to tell them when it changed (§3.2).
  IntColumn get seenPriceSantim => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The last sale, return or customer payment number used on this phone, per business (§4.5).
/// It doesn't go when the business's other rows do: sales not sent yet may
/// still carry its numbers.
@DataClassName('SaleCounterRow')
class SaleCounters extends Table {
  @override
  String get tableName => 'sale_counters';

  TextColumn get businessId => text()();
  IntColumn get lastNumber => integer()();

  @override
  Set<Column> get primaryKey => {businessId};
}

/// Sales completed on this phone, as they were made. [status] is `pending`
/// until the server answers, then `recorded`, or `quarantined` when it holds
/// the sale for the owner. Kept 30 days after they're sent.
@DataClassName('LocalSaleRow')
@TableIndex(name: 'local_sales_time', columns: {#businessId, #locationId, #occurredAt})
class LocalSales extends Table {
  @override
  String get tableName => 'local_sales';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get locationId => text()();
  TextColumn get number => text()();
  TextColumn get priceLevelId => text()();
  TextColumn get taxName => text().nullable()();
  BoolColumn get taxIncluded => boolean()();
  IntColumn get discountSantim => integer()();
  TextColumn get discountReason => text().nullable()();
  IntColumn get taxSantim => integer()();
  IntColumn get totalSantim => integer()();
  TextColumn get actorUserId => text()();
  TextColumn get actorName => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// The customer, their name then, and what was left unpaid (schema 8, slice 6 §4.3).
  TextColumn get customerId => text().nullable()();
  TextColumn get customerName => text().nullable()();
  IntColumn get creditSantim => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A sold line. Its stock movement has the same id.
@DataClassName('LocalSaleLineRow')
@TableIndex(name: 'local_sale_lines_sale', columns: {#saleId})
class LocalSaleLines extends Table {
  @override
  String get tableName => 'local_sale_lines';

  TextColumn get id => text()();
  TextColumn get saleId => text().references(LocalSales, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  TextColumn get productUnitId => text()();
  TextColumn get unitKey => text().nullable()();
  TextColumn get unitName => text().nullable()();
  IntColumn get factorMilli => integer()();
  IntColumn get quantityMilli => integer()();
  IntColumn get listPriceSantim => integer().nullable()();
  IntColumn get priceSantim => integer()();
  TextColumn get priceReason => text().nullable()();
  IntColumn get amountSantim => integer()();
  IntColumn get discountSantim => integer()();
  IntColumn get taxRateBp => integer()();
  IntColumn get taxSantim => integer()();
  IntColumn get totalSantim => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Returns made on this phone. The sale may be another phone's.
@DataClassName('LocalReturnRow')
@TableIndex(name: 'local_returns_sale', columns: {#saleId})
class LocalReturns extends Table {
  @override
  String get tableName => 'local_returns';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get saleId => text()();
  TextColumn get locationId => text()();
  TextColumn get number => text()();
  TextColumn get reason => text()();
  IntColumn get taxSantim => integer()();
  IntColumn get totalSantim => integer()();
  TextColumn get actorUserId => text()();
  TextColumn get actorName => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// The part taken off what the customer owes (schema 8, slice 6 §4.5).
  IntColumn get creditSantim => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Part of a sold line given back. When it goes back to stock, its movement has the same id.
@DataClassName('LocalReturnLineRow')
@TableIndex(name: 'local_return_lines_return', columns: {#returnId})
class LocalReturnLines extends Table {
  @override
  String get tableName => 'local_return_lines';

  TextColumn get id => text()();
  TextColumn get returnId => text().references(LocalReturns, #id, onDelete: KeyAction.cascade)();
  TextColumn get saleLineId => text()();
  IntColumn get quantityMilli => integer()();
  BoolColumn get restock => boolean()();
  IntColumn get taxSantim => integer()();
  IntColumn get totalSantim => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The money of a sale, given back with a return, or received from a
/// customer: always positive.
@DataClassName('LocalPaymentRow')
@TableIndex(name: 'local_payments_sale', columns: {#saleId})
@TableIndex(name: 'local_payments_return', columns: {#returnId})
@TableIndex(name: 'local_payments_customer', columns: {#customerPaymentId})
class LocalPayments extends Table {
  @override
  String get tableName => 'local_payments';

  TextColumn get id => text()();
  TextColumn get saleId => text().nullable().references(LocalSales, #id, onDelete: KeyAction.cascade)();
  TextColumn get returnId => text().nullable().references(LocalReturns, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get method => text()();
  IntColumn get amountSantim => integer()();

  /// Cash only: what the customer gave.
  IntColumn get tenderedSantim => integer().nullable()();
  TextColumn get reference => text().nullable()();

  /// Schema 8 (slice 6 §4.4).
  TextColumn get customerPaymentId => text().nullable().references(LocalCustomerPayments, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {id};
}

// ---- Customers (schema 8, slice 6 spec §8) ----

/// Customers as the server has them, and those added or changed here and
/// not sent yet (`version` and `stale` as in the catalog). Only on phones
/// where someone may see customers.
@DataClassName('CustomerRow')
@TableIndex(name: 'cached_customers_search', columns: {#businessId, #nameNorm})
class CachedCustomers extends Table {
  @override
  String get tableName => 'cached_customers';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// [name] normalized for search, as for products.
  TextColumn get nameNorm => text()();
  TextColumn get phone => text().nullable()();

  /// [phone] as `phoneDigits` gives it, for search and to find the same number.
  TextColumn get phoneDigits => text().withDefault(const Constant(''))();
  TextColumn get note => text().nullable()();

  /// The most they may owe; null: no limit, 0: no credit.
  IntColumn get creditLimitSantim => integer().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// What a customer owes, as last pulled or answered. [version] rises by
/// one with each entry the server records. The customer may arrive after it.
@DataClassName('CustomerBalanceRow')
class CachedCustomerBalances extends Table {
  @override
  String get tableName => 'cached_customer_balances';

  TextColumn get customerId => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();

  /// Below zero when they paid ahead.
  IntColumn get balanceSantim => integer()();
  IntColumn get version => integer()();
  DateTimeColumn get lastPaidAt => dateTime().nullable()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {customerId};
}

/// Changes to a debt made on this phone, kept until the pulled balance
/// includes them, by the rule of [StockMovements]: `pending` ones count, and
/// `confirmed` ones with a [balanceVersion] above the pulled version. A
/// sale's, return's or payment's entry has its id.
@DataClassName('CustomerEntryRow')
@TableIndex(name: 'local_customer_entries_customer', columns: {#customerId})
class LocalCustomerEntries extends Table {
  @override
  String get tableName => 'local_customer_entries';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get customerId => text()();
  TextColumn get locationId => text()();

  /// `opening`, `sale`, `return`, `payment` or `correction`.
  TextColumn get kind => text()();
  TextColumn get reason => text().nullable()();

  /// Santim; positive when they owe more.
  IntColumn get amountSantim => integer()();

  /// The number and the whole amount of the sale, return or payment.
  TextColumn get number => text().nullable()();
  IntColumn get totalSantim => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get actorUserId => text()();
  TextColumn get actorName => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get balanceVersion => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Money received from customers on this phone, as it was recorded, for its
/// receipt. [status] and how long it's kept are as for [LocalSales].
@DataClassName('LocalCustomerPaymentRow')
class LocalCustomerPayments extends Table {
  @override
  String get tableName => 'local_customer_payments';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get customerId => text()();
  TextColumn get customerName => text()();
  TextColumn get locationId => text()();
  TextColumn get number => text()();
  IntColumn get totalSantim => integer()();

  /// What they owed after it, as this phone knew it.
  IntColumn get owedAfterSantim => integer()();
  TextColumn get actorUserId => text()();
  TextColumn get actorName => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    CachedBusinesses,
    CachedMemberships,
    CachedAccess,
    CachedLocations,
    CachedCategories,
    CachedProducts,
    CachedProductUnits,
    CachedPriceLevels,
    CachedPrices,
    CachedStockBalances,
    StockMovements,
    Carts,
    CartLines,
    SaleCounters,
    LocalSales,
    LocalSaleLines,
    LocalReturns,
    LocalReturnLines,
    LocalPayments,
    CachedCustomers,
    CachedCustomerBalances,
    LocalCustomerEntries,
    LocalCustomerPayments,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file on the phone (`stock.sqlite` in the app's documents).
  factory AppDatabase.onDevice() => AppDatabase(driftDatabase(name: 'stock'));

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(cachedAccess, cachedAccess.lockAfterMinutes);
      if (from < 3) await m.addColumn(cachedLocations, cachedLocations.stale);
      if (from < 4) {
        for (final column in [
          cachedBusinesses.pricesPerLocation,
          cachedBusinesses.taxName,
          cachedBusinesses.taxRateBp,
          cachedBusinesses.taxIncluded,
        ]) {
          await m.addColumn(cachedBusinesses, column);
        }
        for (final TableInfo<Table, Object?> table in [cachedCategories, cachedProducts, cachedProductUnits, cachedPriceLevels, cachedPrices]) {
          await m.createTable(table);
        }
        await m.createIndex(cachedProductsSearch);
        await m.createIndex(cachedProductUnitsProduct);
        await m.createIndex(cachedPricesUnit);
      }
      if (from < 5) {
        // A phone coming from 3 got today's products table above.
        if (from == 4) await m.addColumn(cachedProducts, cachedProducts.lowStockMilli);
        await m.createTable(cachedStockBalances);
        await m.createTable(stockMovements);
        await m.createIndex(stockMovementsProduct);
      }
      if (from < 6) {
        for (final TableInfo<Table, Object?> table in [carts, cartLines, saleCounters, localSales, localSaleLines, localReturns, localReturnLines, localPayments]) {
          await m.createTable(table);
        }
        for (final index in [cartLinesCart, localSalesTime, localSaleLinesSale, localReturnsSale, localReturnLinesReturn, localPaymentsSale, localPaymentsReturn]) {
          await m.createIndex(index);
        }
      }
      if (from < 7) {
        for (final column in [cachedBusinesses.city, cachedBusinesses.address, cachedBusinesses.tin]) {
          await m.addColumn(cachedBusinesses, column);
        }
      }
      if (from < 8) {
        for (final TableInfo<Table, Object?> table in [cachedCustomers, cachedCustomerBalances, localCustomerEntries, localCustomerPayments]) {
          await m.createTable(table);
        }
        // A phone coming from before 6 got today's sales tables above.
        if (from >= 6) {
          await m.addColumn(carts, carts.customerId);
          for (final column in [localSales.customerId, localSales.customerName, localSales.creditSantim]) {
            await m.addColumn(localSales, column);
          }
          await m.addColumn(localReturns, localReturns.creditSantim);
          await m.addColumn(localPayments, localPayments.customerPaymentId);
        }
        for (final index in [cachedCustomersSearch, localCustomerEntriesCustomer, localPaymentsCustomer]) {
          await m.createIndex(index);
        }
      }
    },
    // Deleting a business removes its rows in the other tables.
    beforeOpen: (details) async => customStatement('PRAGMA foreign_keys = ON'),
  );
}
