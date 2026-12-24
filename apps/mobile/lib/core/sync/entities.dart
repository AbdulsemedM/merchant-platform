import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../catalog/name_search.dart';
import '../customers/customers.dart' show phoneDigits;
import '../db/app_database.dart';
import 'business_transport.dart';
import 'customer_sync.dart';
import 'sale_writes.dart';
import 'stock_sync.dart';

// The synced entities (slice 2 spec §8). The account of every change is a
// business (ADR 0001), so each adapter writes the rows of the business the
// change says it belongs to, never "the selected business", which can change
// while a sync runs.

/// Entity names, as the server's feed and synclane know them.
abstract final class SyncedEntity {
  static const business = 'business';
  static const locations = 'locations';
  static const categories = 'categories';
  static const priceLevels = 'price-levels';
  static const products = 'products';
  static const prices = 'prices';
  static const stockBalances = 'stock-balances';
  static const stockMovements = 'stock-movements';
  static const stockCounts = 'stock-counts';
  static const sales = 'sales';
  static const saleReturns = 'sale-returns';
  static const customers = 'customers';
  static const customerBalances = 'customer-balances';
  static const customerPayments = 'customer-payments';
  static const customerEntries = 'customer-entries';
}

/// The registry, in pull order: the business row first, then its locations.
SyncEntityRegistry syncEntities(AppDatabase db) => SyncEntityRegistry([
  SyncEntity(
    name: SyncedEntity.business,
    // Pull only: business settings are still changed online (slice 2 spec §2).
    endpoint: const RestEndpoint(create: '/'),
    serverIdFrom: null,
    pull: const PullEndpoint('/sync/business/changes'),
    adapter: BusinessAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.locations,
    endpoint: const RestEndpoint(create: '/locations', update: '/locations/{id}'),
    // The phone makes each location's id (UUIDv7); the server keeps it.
    serverIdFrom: null,
    // The server's version wins, and the person is told (slice 2 spec §3.4).
    conflictResolver: ConflictStrategy.serverWins.resolver(),
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/locations/changes'),
    adapter: LocationsAdapter(db),
  ),
  // The catalog (slice 3 spec §7). The server's version wins every conflict,
  // and the person is told (§3.5, ADR 0001).
  SyncEntity(
    name: SyncedEntity.categories,
    endpoint: const RestEndpoint(create: '/categories', update: '/categories/{id}'),
    serverIdFrom: null,
    conflictResolver: ConflictStrategy.serverWins.resolver(),
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/categories/changes'),
    adapter: CategoriesAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.priceLevels,
    endpoint: const RestEndpoint(create: '/price-levels', update: '/price-levels/{id}'),
    serverIdFrom: null,
    conflictResolver: ConflictStrategy.serverWins.resolver(),
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/price-levels/changes'),
    adapter: PriceLevelsAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.products,
    endpoint: const RestEndpoint(create: '/products', update: '/products/{id}'),
    // A product filed under a category made offline waits for it.
    references: const {'categoryId': SyncedEntity.categories},
    serverIdFrom: null,
    conflictResolver: ConflictStrategy.serverWins.resolver(),
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/products/changes'),
    adapter: ProductsAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.prices,
    // One record per unit, level and location, its id derived from them:
    // every write is a PUT, "no price yet" being version 0 (§4.5).
    endpoint: const RestEndpoint(
      create: '/prices/{id}',
      update: '/prices/{id}',
      createMethod: SyncHttpMethod.put,
      updateMethod: SyncHttpMethod.put,
    ),
    references: const {
      productKey: SyncedEntity.products,
      'priceLevelId': SyncedEntity.priceLevels,
      'locationId': SyncedEntity.locations,
    },
    serverIdFrom: null,
    conflictResolver: ConflictStrategy.serverWins.resolver(),
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/prices/changes'),
    adapter: PricesAdapter(db),
  ),
  // Stock (slice 4 spec §8). Balances are pulled, kept by the server only.
  SyncEntity(
    name: SyncedEntity.stockBalances,
    endpoint: const RestEndpoint(create: '/'),
    serverIdFrom: null,
    pull: const PullEndpoint('/sync/stock-balances/changes'),
    adapter: StockBalancesAdapter(db),
  ),
  // Movements and counts are commands, pushed and never pulled: applied once
  // (idempotent on the id), or held for the owner (202).
  SyncEntity(
    name: SyncedEntity.stockMovements,
    endpoint: const RestEndpoint(create: '/stock/movements'),
    references: const {'productId': SyncedEntity.products, 'locationId': SyncedEntity.locations},
    serverIdFrom: null,
    pull: null,
    adapter: StockMovementsAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.stockCounts,
    endpoint: const RestEndpoint(create: '/stock/counts'),
    references: const {'locationId': SyncedEntity.locations},
    serverIdFrom: null,
    pull: null,
    adapter: StockCountsAdapter(db),
  ),
  // Customers and what they owe (slice 6 spec §8). The server sends them
  // only to phones where someone may see them (§5).
  SyncEntity(
    name: SyncedEntity.customers,
    endpoint: const RestEndpoint(create: '/customers', update: '/customers/{id}'),
    serverIdFrom: null,
    conflictResolver: settleCustomerEdit,
    remoteStateFrom: remoteStateFromApi,
    pull: const PullEndpoint('/sync/customers/changes'),
    adapter: CustomersAdapter(db),
  ),
  SyncEntity(
    name: SyncedEntity.customerBalances,
    endpoint: const RestEndpoint(create: '/'),
    serverIdFrom: null,
    pull: const PullEndpoint('/sync/customer-balances/changes'),
    adapter: CustomerBalancesAdapter(db),
  ),
  // Money received waits for a customer added offline (§4.6).
  SyncEntity(
    name: SyncedEntity.customerPayments,
    endpoint: const RestEndpoint(create: '/customer-payments'),
    references: const {'customerId': SyncedEntity.customers, 'locationId': SyncedEntity.locations},
    serverIdFrom: null,
    pull: null,
    adapter: CustomerPaymentsAdapter(db),
  ),
  // Old debts and corrections.
  SyncEntity(
    name: SyncedEntity.customerEntries,
    endpoint: const RestEndpoint(create: '/customer-entries'),
    references: const {'customerId': SyncedEntity.customers, 'locationId': SyncedEntity.locations},
    serverIdFrom: null,
    pull: null,
    adapter: CustomerEntriesAdapter(db),
  ),
  // Sales and returns are commands too (slice 5 spec §4). A return waits
  // for its sale, and fails with it (§4.7).
  SyncEntity(
    name: SyncedEntity.sales,
    endpoint: const RestEndpoint(create: '/sales'),
    references: const {
      productsKey: SyncedEntity.products,
      'customerId': SyncedEntity.customers,
      'priceLevelId': SyncedEntity.priceLevels,
      'locationId': SyncedEntity.locations,
    },
    serverIdFrom: null,
    pull: null,
    adapter: SaleCommandsAdapter.sales(db),
  ),
  SyncEntity(
    name: SyncedEntity.saleReturns,
    endpoint: const RestEndpoint(create: '/sale-returns'),
    references: const {'saleId': SyncedEntity.sales},
    serverIdFrom: null,
    pull: null,
    adapter: SaleCommandsAdapter.returns(db),
  ),
]);

/// The server's state of a location in an answer. A `412 version_conflict`
/// carries it in `details.current` (`{ code, message, details: { current } }`);
/// a successful write returns the location, with its version in `ETag`.
/// synclane reads both: to settle a conflict, and to move later changes of
/// the same location to the version a write returned.
RemoteState remoteStateFromApi(SyncResponse response) => switch (response.body) {
  {'details': {'current': final Map<String, Object?> current}} => (
    data: current,
    version: switch (current['version']) {
      final int v => '$v',
      _ => null,
    },
  ),
  _ => remoteStateFromBody(response),
};

/// A version from an `ETag` (`"3"`, `W/"3"`) or a feed row (`3`).
int? parseVersion(String? raw) =>
    raw == null ? null : int.tryParse(raw.replaceFirst('W/', '').replaceAll('"', '').trim());

Future<bool> _hasBusiness(AppDatabase db, String businessId) async =>
    await (db.select(db.cachedBusinesses)..where((b) => b.id.equals(businessId))).getSingleOrNull() != null;

/// Writes pulled locations into `cached_locations`.
class LocationsAdapter extends SyncEntityAdapter {
  const LocationsAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    if (changes.isEmpty) return;
    final businessId = changes.first.accountId!;
    // Nobody on this phone belongs to it any more: nothing to keep.
    if (!await _hasBusiness(_db, businessId)) return;
    for (final change in changes) {
      final row = _db.cachedLocations;
      switch (change.type) {
        case RemoteChangeType.delete:
          await (_db.delete(row)..where((l) => l.id.equals(change.entityId) & l.businessId.equals(businessId))).go();
        case RemoteChangeType.upsert when change.hasPendingLocalChanges:
          // A change made here is on its way. Its answer, or the conflict
          // rule, settles the row; until then the person sees their own edit.
          await (_db.update(row)..where((l) => l.id.equals(change.entityId))).write(
            const CachedLocationsCompanion(stale: Value(false)),
          );
        case RemoteChangeType.upsert:
          await _upsert(businessId, change.entityId, change.data!);
      }
    }
  }

  Future<void> _upsert(String businessId, String id, Map<String, Object?> data) async {
    final existing = await (_db.select(_db.cachedLocations)..where((l) => l.id.equals(id))).getSingleOrNull();
    final values = CachedLocationsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      kind: Value(data['kind']! as String),
      name: Value(data['name']! as String),
      code: Value(data['code']! as String),
      canSell: Value(data['canSell']! as bool),
      active: Value(data['active']! as bool),
      version: Value(data['version']! as int),
      stale: const Value(false),
    );
    if (existing != null) {
      await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(id))).write(values);
    } else {
      await _db.into(_db.cachedLocations).insert(values.copyWith(position: Value(await nextPosition(_db, businessId))));
    }
  }

  /// The server accepted a change made here: store its version, and for a
  /// new location the code the server chose if the person left it empty.
  /// The other fields already show what the person did; a later change of
  /// theirs may still be on its way, and the next pull brings the rest.
  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final data = acknowledgement.data;
    final version = switch (data?['version']) {
      final int v => v,
      _ => parseVersion(acknowledgement.serverVersion),
    };
    if (version == null) return;
    final id = acknowledgement.entityId;
    await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(id))).write(
      CachedLocationsCompanion(version: Value(version)),
    );
    if (data?['code'] case final String code) {
      await (_db.update(_db.cachedLocations)..where((l) => l.id.equals(id) & l.code.equals(''))).write(
        CachedLocationsCompanion(code: Value(code)),
      );
    }
  }

  /// The locations the phone may see changed: everything from the server
  /// is sent again. Rows it doesn't send are deleted at the end, except
  /// locations added here and not sent yet (version 0).
  @override
  Future<void> prepareFullResyncFor(String accountId) =>
      (_db.update(_db.cachedLocations)..where((l) => l.businessId.equals(accountId) & l.version.isBiggerThanValue(0))).write(
        const CachedLocationsCompanion(stale: Value(true)),
      );

  @override
  Future<void> completeFullResyncFor(String accountId) =>
      (_db.delete(_db.cachedLocations)..where((l) => l.businessId.equals(accountId) & l.stale.equals(true))).go();
}

/// The position after the last of [businessId]'s locations.
Future<int> nextPosition(AppDatabase db, String businessId) async {
  final last = db.cachedLocations.position.max();
  final max = await (db.selectOnly(db.cachedLocations)
        ..addColumns([last])
        ..where(db.cachedLocations.businessId.equals(businessId)))
      .map((r) => r.read(last))
      .getSingle();
  return (max ?? -1) + 1;
}

/// Writes the pulled business row: its details and settings in `cached_businesses`,
/// its lock time in everyone's cached access.
class BusinessAdapter extends SyncEntityAdapter {
  const BusinessAdapter(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    for (final change in changes) {
      final data = change.data;
      if (change.type != RemoteChangeType.upsert || data == null) continue;
      final id = change.entityId;
      await (_db.update(_db.cachedBusinesses)..where((b) => b.id.equals(id))).write(
        CachedBusinessesCompanion(
          name: Value(data['name']! as String),
          phone: Value(data['phone'] as String?),
          city: Value(data['city'] as String?),
          address: Value(data['address'] as String?),
          tin: Value(data['tin'] as String?),
        ),
      );
      // Older feed rows have no price or tax settings: they mean the defaults.
      final tax = data['tax'];
      await (_db.update(_db.cachedBusinesses)..where((b) => b.id.equals(id))).write(
        CachedBusinessesCompanion(
          pricesPerLocation: Value((data['pricesPerLocation'] as bool?) ?? false),
          taxName: Value(tax is Map<String, Object?> ? tax['name'] as String? : null),
          taxRateBp: Value(tax is Map<String, Object?> ? tax['rateBp'] as int? : null),
          taxIncluded: Value(tax is Map<String, Object?> ? (tax['included'] as bool?) ?? true : true),
        ),
      );
      if (data['lockAfterMinutes'] case final int minutes) {
        await (_db.update(_db.cachedAccess)..where((a) => a.businessId.equals(id))).write(
          CachedAccessCompanion(lockAfterMinutes: Value(minutes)),
        );
      }
    }
  }
}


// ---- Catalog (slice 3 spec §8) ----

/// What the catalog adapters share with [LocationsAdapter]: a change made
/// here and not settled yet keeps the person's version; an acknowledgement
/// stores the server's version; a full resync deletes what the server no
/// longer sends, except records made here and not sent yet (version 0).
abstract class _CatalogAdapter extends SyncEntityAdapter {
  const _CatalogAdapter(this.db);

  final AppDatabase db;

  Future<void> upsert(String businessId, String id, Map<String, Object?> data);
  Future<void> setVersion(String id, int version);
  Future<void> clearStale(String id);
  Future<void> markStale(String businessId);
  Future<void> deleteStale(String businessId);

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async {
    if (changes.isEmpty) return;
    final businessId = changes.first.accountId!;
    if (!await _hasBusiness(db, businessId)) return;
    for (final change in changes) {
      switch (change.type) {
        case RemoteChangeType.delete:
          // The catalog is archived, never deleted (§4.7).
          continue;
        case RemoteChangeType.upsert when change.hasPendingLocalChanges:
          await clearStale(change.entityId);
        case RemoteChangeType.upsert:
          await upsert(businessId, change.entityId, change.data!);
      }
    }
  }

  @override
  Future<void> applyAcknowledgement(SyncAcknowledgement acknowledgement) async {
    final version = switch (acknowledgement.data?['version']) {
      final int v => v,
      _ => parseVersion(acknowledgement.serverVersion),
    };
    if (version != null) await setVersion(acknowledgement.entityId, version);
  }

  @override
  Future<void> prepareFullResyncFor(String accountId) => markStale(accountId);

  @override
  Future<void> completeFullResyncFor(String accountId) => deleteStale(accountId);
}

class CategoriesAdapter extends _CatalogAdapter {
  const CategoriesAdapter(super.db);

  $CachedCategoriesTable get _t => db.cachedCategories;

  @override
  Future<void> upsert(String businessId, String id, Map<String, Object?> data) => db
      .into(_t)
      .insertOnConflictUpdate(
        CachedCategoriesCompanion.insert(
          id: id,
          businessId: businessId,
          name: data['name']! as String,
          sort: Value((data['sort'] as int?) ?? 0),
          archived: Value((data['archived'] as bool?) ?? false),
          version: data['version']! as int,
          stale: const Value(false),
        ),
      );

  @override
  Future<void> setVersion(String id, int version) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(CachedCategoriesCompanion(version: Value(version)));

  @override
  Future<void> clearStale(String id) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(const CachedCategoriesCompanion(stale: Value(false)));

  @override
  Future<void> markStale(String businessId) => (db.update(_t)
        ..where((r) => r.businessId.equals(businessId) & r.version.isBiggerThanValue(0)))
      .write(const CachedCategoriesCompanion(stale: Value(true)));

  @override
  Future<void> deleteStale(String businessId) =>
      (db.delete(_t)..where((r) => r.businessId.equals(businessId) & r.stale.equals(true))).go();
}

class PriceLevelsAdapter extends _CatalogAdapter {
  const PriceLevelsAdapter(super.db);

  $CachedPriceLevelsTable get _t => db.cachedPriceLevels;

  @override
  Future<void> upsert(String businessId, String id, Map<String, Object?> data) => db
      .into(_t)
      .insertOnConflictUpdate(
        CachedPriceLevelsCompanion.insert(
          id: id,
          businessId: businessId,
          levelKey: Value(data['key'] as String?),
          name: Value(data['name'] as String?),
          sort: Value((data['sort'] as int?) ?? 0),
          archived: Value((data['archived'] as bool?) ?? false),
          version: data['version']! as int,
          stale: const Value(false),
        ),
      );

  @override
  Future<void> setVersion(String id, int version) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(CachedPriceLevelsCompanion(version: Value(version)));

  @override
  Future<void> clearStale(String id) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(const CachedPriceLevelsCompanion(stale: Value(false)));

  @override
  Future<void> markStale(String businessId) => (db.update(_t)
        ..where((r) => r.businessId.equals(businessId) & r.version.isBiggerThanValue(0)))
      .write(const CachedPriceLevelsCompanion(stale: Value(true)));

  @override
  Future<void> deleteStale(String businessId) =>
      (db.delete(_t)..where((r) => r.businessId.equals(businessId) & r.stale.equals(true))).go();
}

/// A product and its units, written together: they share one version.
class ProductsAdapter extends _CatalogAdapter {
  const ProductsAdapter(super.db);

  $CachedProductsTable get _t => db.cachedProducts;

  @override
  Future<void> upsert(String businessId, String id, Map<String, Object?> data) async {
    final name = data['name']! as String;
    await db
        .into(_t)
        .insertOnConflictUpdate(
          CachedProductsCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            nameNorm: normalizeName(name),
            categoryId: Value(data['categoryId'] as String?),
            code: Value(data['code'] as String?),
            taxExempt: Value((data['taxExempt'] as bool?) ?? false),
            archived: Value((data['archived'] as bool?) ?? false),
            version: data['version']! as int,
            stale: const Value(false),
            // Older feed rows have no level: none.
            lowStockMilli: Value(data['lowStockMilli'] as int?),
          ),
        );
    for (final raw in (data['units'] as List<Object?>?) ?? const []) {
      final u = raw! as Map<String, Object?>;
      await db
          .into(db.cachedProductUnits)
          .insertOnConflictUpdate(
            CachedProductUnitsCompanion.insert(
              id: u['id']! as String,
              businessId: businessId,
              productId: id,
              unitKey: Value(u['key'] as String?),
              name: Value(u['name'] as String?),
              factorMilli: u['factorMilli']! as int,
              isBase: u['isBase']! as bool,
              sort: Value((u['sort'] as int?) ?? 0),
              archived: Value((u['archived'] as bool?) ?? false),
            ),
          );
    }
  }

  @override
  Future<void> setVersion(String id, int version) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(CachedProductsCompanion(version: Value(version)));

  @override
  Future<void> clearStale(String id) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(const CachedProductsCompanion(stale: Value(false)));

  @override
  Future<void> markStale(String businessId) => (db.update(_t)
        ..where((r) => r.businessId.equals(businessId) & r.version.isBiggerThanValue(0)))
      .write(const CachedProductsCompanion(stale: Value(true)));

  @override
  Future<void> deleteStale(String businessId) =>
      (db.delete(_t)..where((r) => r.businessId.equals(businessId) & r.stale.equals(true))).go();
}

class PricesAdapter extends _CatalogAdapter {
  const PricesAdapter(super.db);

  $CachedPricesTable get _t => db.cachedPrices;

  @override
  Future<void> upsert(String businessId, String id, Map<String, Object?> data) => db
      .into(_t)
      .insertOnConflictUpdate(
        CachedPricesCompanion.insert(
          id: id,
          businessId: businessId,
          productUnitId: data['productUnitId']! as String,
          priceLevelId: data['priceLevelId']! as String,
          locationId: Value(data['locationId'] as String?),
          priceSantim: Value(data['priceSantim'] as int?),
          version: data['version']! as int,
          stale: const Value(false),
        ),
      );

  @override
  Future<void> setVersion(String id, int version) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(CachedPricesCompanion(version: Value(version)));

  @override
  Future<void> clearStale(String id) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(const CachedPricesCompanion(stale: Value(false)));

  /// A location's prices leave the phone with the location (slice 2 spec §4.8).
  @override
  Future<void> markStale(String businessId) => (db.update(_t)
        ..where((r) => r.businessId.equals(businessId) & r.version.isBiggerThanValue(0)))
      .write(const CachedPricesCompanion(stale: Value(true)));

  @override
  Future<void> deleteStale(String businessId) =>
      (db.delete(_t)..where((r) => r.businessId.equals(businessId) & r.stale.equals(true))).go();
}

// ---- Customers (slice 6 spec §8) ----

/// When the phone may no longer see customers, a full resync brings none and
/// deletes them (§5).
class CustomersAdapter extends _CatalogAdapter {
  const CustomersAdapter(super.db);

  $CachedCustomersTable get _t => db.cachedCustomers;

  @override
  Future<void> upsert(String businessId, String id, Map<String, Object?> data) {
    final name = data['name']! as String;
    final phone = data['phone'] as String?;
    return db
        .into(_t)
        .insertOnConflictUpdate(
          CachedCustomersCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            nameNorm: normalizeName(name),
            phone: Value(phone),
            phoneDigits: Value(phoneDigits(phone)),
            note: Value(data['note'] as String?),
            creditLimitSantim: Value(data['creditLimitSantim'] as int?),
            archived: Value(data['archived']! as bool),
            version: data['version']! as int,
            stale: const Value(false),
          ),
        );
  }

  @override
  Future<void> setVersion(String id, int version) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(CachedCustomersCompanion(version: Value(version)));

  @override
  Future<void> clearStale(String id) =>
      (db.update(_t)..where((r) => r.id.equals(id))).write(const CachedCustomersCompanion(stale: Value(false)));

  @override
  Future<void> markStale(String businessId) => (db.update(_t)
        ..where((r) => r.businessId.equals(businessId) & r.version.isBiggerThanValue(0)))
      .write(const CachedCustomersCompanion(stale: Value(true)));

  @override
  Future<void> deleteStale(String businessId) =>
      (db.delete(_t)..where((r) => r.businessId.equals(businessId) & r.stale.equals(true))).go();
}
