import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../catalog/catalog.dart';
import '../catalog/name_search.dart';
import '../catalog/price_id.dart';
import '../db/app_database.dart';
import 'business_transport.dart';
import 'entities.dart';

/// A change to a field that may be cleared: `(to: null)` clears it, a null
/// change leaves it as it is.
typedef Change<T> = ({T? to});

/// Changing the catalog on the phone, online or not (slice 3 spec §3, §8).
/// Each write saves the rows and queues the change in one transaction, in
/// the name of `actorId`, as locations do (slice 2 spec §4.1).
class CatalogWrites {
  CatalogWrites(this._db, this._queue);

  final AppDatabase _db;
  final OperationQueue _queue;

  // ---- Products ----

  Future<void> createProduct(
    String businessId, {
    required String actorId,
    required String id,
    required String name,
    String? categoryId,
    String? code,
    bool taxExempt = false,
    int? lowStockMilli,
    required List<ProductUnit> units,
  }) => _db.transaction(() async {
    await _db
        .into(_db.cachedProducts)
        .insert(
          CachedProductsCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            nameNorm: normalizeName(name),
            categoryId: Value(categoryId),
            code: Value(code),
            taxExempt: Value(taxExempt),
            lowStockMilli: Value(lowStockMilli),
            version: 0,
          ),
        );
    await _writeUnits(businessId, id, units);
    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.products,
        id: id,
        data: {
          'id': id,
          'name': name,
          'categoryId': ?categoryId,
          'code': ?code,
          'taxExempt': taxExempt,
          'lowStockMilli': ?lowStockMilli,
          'units': [for (final u in units) u.toJson()],
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
  });

  /// Changes the given fields of [productId]; [units] is the full list, new
  /// ones included. Nothing is queued when nothing changes.
  Future<void> updateProduct(
    String businessId,
    String productId, {
    required String actorId,
    String? name,
    Change<String>? category,
    Change<String>? code,
    bool? taxExempt,
    bool? archived,
    Change<int>? lowStock,
    List<ProductUnit>? units,
  }) => _db.transaction(() async {
    final row = await (_db.select(_db.cachedProducts)..where((p) => p.id.equals(productId))).getSingle();
    final current = await _units(productId);
    final unitsChanged = units != null && !_sameUnits(current, units);
    final changes = <String, Object?>{
      if (name != null && name != row.name) 'name': name,
      if (category != null && category.to != row.categoryId) 'categoryId': category.to,
      if (code != null && code.to != row.code) 'code': code.to,
      if (taxExempt != null && taxExempt != row.taxExempt) 'taxExempt': taxExempt,
      if (archived != null && archived != row.archived) 'archived': archived,
      if (lowStock != null && lowStock.to != row.lowStockMilli) 'lowStockMilli': lowStock.to,
      if (unitsChanged) 'units': [for (final u in units) u.toJson()],
    };
    if (changes.isEmpty) return;
    final before = <String, Object?>{
      for (final key in changes.keys)
        key: switch (key) {
          'name' => row.name,
          'categoryId' => row.categoryId,
          'code' => row.code,
          'taxExempt' => row.taxExempt,
          'archived' => row.archived,
          'lowStockMilli' => row.lowStockMilli,
          _ => [for (final u in current) u.toJson()],
        },
    };
    await (_db.update(_db.cachedProducts)..where((p) => p.id.equals(productId))).write(
      CachedProductsCompanion(
        name: changes.containsKey('name') ? Value(name!) : const Value.absent(),
        nameNorm: changes.containsKey('name') ? Value(normalizeName(name!)) : const Value.absent(),
        categoryId: changes.containsKey('categoryId') ? Value(category!.to) : const Value.absent(),
        code: changes.containsKey('code') ? Value(code!.to) : const Value.absent(),
        taxExempt: Value.absentIfNull(changes['taxExempt'] as bool?),
        archived: Value.absentIfNull(changes['archived'] as bool?),
        lowStockMilli: changes.containsKey('lowStockMilli') ? Value(lowStock!.to) : const Value.absent(),
      ),
    );
    if (unitsChanged) await _writeUnits(businessId, productId, units);
    await _queue.enqueue(
      SyncMutation.update(
        entity: SyncedEntity.products,
        id: productId,
        data: {...changes, actorKey: actorId, beforeKey: before},
        // Version 0 for a product not sent yet: synclane moves it to the
        // version the create gets (slice 2 spec §4.9).
        baseVersion: '${row.version}',
      ),
      accountId: businessId,
    );
  });

  // ---- Prices ----

  /// Sets (or with null clears) the price of [unitId] at [levelId], for the
  /// business or for [locationId] (§4.5). The id is derived from the three,
  /// so the same price set on two phones meets as one record.
  Future<void> setPrice(
    String businessId, {
    required String actorId,
    required String productId,
    required String unitId,
    required String levelId,
    String? locationId,
    required int? priceSantim,
  }) => _db.transaction(() async {
    final id = priceId(unitId, levelId, locationId);
    final row = await (_db.select(_db.cachedPrices)..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row != null && row.priceSantim == priceSantim) return;
    if (row == null && priceSantim == null) return;
    await _db
        .into(_db.cachedPrices)
        .insertOnConflictUpdate(
          CachedPricesCompanion.insert(
            id: id,
            businessId: businessId,
            productUnitId: unitId,
            priceLevelId: levelId,
            locationId: Value(locationId),
            priceSantim: Value(priceSantim),
            version: row?.version ?? 0,
          ),
        );
    await _queue.enqueue(
      SyncMutation.update(
        entity: SyncedEntity.prices,
        id: id,
        data: {
          'productUnitId': unitId,
          'priceLevelId': levelId,
          'locationId': locationId,
          'priceSantim': priceSantim,
          // Not sent: tells synclane to wait for the product's create (references).
          productKey: productId,
          actorKey: actorId,
          beforeKey: {'priceSantim': row?.priceSantim, 'existed': row != null},
        },
        // "No price yet" is version 0: the server refuses it if another phone set one first.
        baseVersion: '${row?.version ?? 0}',
      ),
      accountId: businessId,
    );
  });

  // ---- Categories ----

  Future<void> createCategory(String businessId, {required String actorId, required String id, required String name, int sort = 0}) =>
      _db.transaction(() async {
        await _db
            .into(_db.cachedCategories)
            .insert(CachedCategoriesCompanion.insert(id: id, businessId: businessId, name: name, sort: Value(sort), version: 0));
        await _queue.enqueue(
          SyncMutation.create(
            entity: SyncedEntity.categories,
            id: id,
            data: {'id': id, 'name': name, 'sort': sort, actorKey: actorId},
          ),
          accountId: businessId,
        );
      });

  Future<void> updateCategory(String businessId, String id, {required String actorId, String? name, bool? archived}) =>
      _db.transaction(() async {
        final row = await (_db.select(_db.cachedCategories)..where((c) => c.id.equals(id))).getSingle();
        final changes = <String, Object>{
          if (name != null && name != row.name) 'name': name,
          if (archived != null && archived != row.archived) 'archived': archived,
        };
        if (changes.isEmpty) return;
        await (_db.update(_db.cachedCategories)..where((c) => c.id.equals(id))).write(
          CachedCategoriesCompanion(name: Value.absentIfNull(changes['name'] as String?), archived: Value.absentIfNull(changes['archived'] as bool?)),
        );
        await _queue.enqueue(
          SyncMutation.update(
            entity: SyncedEntity.categories,
            id: id,
            data: {...changes, actorKey: actorId, beforeKey: {'name': row.name, 'archived': row.archived}},
            baseVersion: '${row.version}',
          ),
          accountId: businessId,
        );
      });

  // ---- Price levels ----

  Future<void> createPriceLevel(String businessId, {required String actorId, required String id, required String name, required int sort}) =>
      _db.transaction(() async {
        await _db
            .into(_db.cachedPriceLevels)
            .insert(CachedPriceLevelsCompanion.insert(id: id, businessId: businessId, name: Value(name), sort: Value(sort), version: 0));
        await _queue.enqueue(
          SyncMutation.create(
            entity: SyncedEntity.priceLevels,
            id: id,
            data: {'id': id, 'name': name, 'sort': sort, actorKey: actorId},
          ),
          accountId: businessId,
        );
      });

  /// Renaming replaces the built-in name (`retail`), shown in each person's language.
  Future<void> updatePriceLevel(String businessId, String id, {required String actorId, String? name, bool? archived}) =>
      _db.transaction(() async {
        final row = await (_db.select(_db.cachedPriceLevels)..where((l) => l.id.equals(id))).getSingle();
        final changes = <String, Object>{
          if (name != null && name != row.name) 'name': name,
          if (archived != null && archived != row.archived) 'archived': archived,
        };
        if (changes.isEmpty) return;
        await (_db.update(_db.cachedPriceLevels)..where((l) => l.id.equals(id))).write(
          CachedPriceLevelsCompanion(
            name: changes.containsKey('name') ? Value(name) : const Value.absent(),
            levelKey: changes.containsKey('name') ? const Value(null) : const Value.absent(),
            archived: Value.absentIfNull(changes['archived'] as bool?),
          ),
        );
        await _queue.enqueue(
          SyncMutation.update(
            entity: SyncedEntity.priceLevels,
            id: id,
            data: {
              ...changes,
              actorKey: actorId,
              beforeKey: {'name': row.name, 'key': row.levelKey, 'archived': row.archived},
            },
            baseVersion: '${row.version}',
          ),
          accountId: businessId,
        );
      });

  // ---- Undo ----

  /// Undoes a change the person discarded from the sync screen, in the same
  /// transaction that cancels it.
  Future<void> undo(SyncOperation operation) async {
    final id = operation.entityId;
    final before = operation.payload[beforeKey];
    final isCreate = operation.operationType == SyncOperationType.create;
    switch (operation.entityName) {
      case SyncedEntity.products when isCreate:
        await (_db.delete(_db.cachedProducts)..where((p) => p.id.equals(id) & p.version.equals(0))).go();
      case SyncedEntity.products when before is Map<String, Object?>:
        await (_db.update(_db.cachedProducts)..where((p) => p.id.equals(id))).write(
          CachedProductsCompanion(
            name: before.containsKey('name') ? Value(before['name']! as String) : const Value.absent(),
            nameNorm: before.containsKey('name') ? Value(normalizeName(before['name']! as String)) : const Value.absent(),
            categoryId: before.containsKey('categoryId') ? Value(before['categoryId'] as String?) : const Value.absent(),
            code: before.containsKey('code') ? Value(before['code'] as String?) : const Value.absent(),
            taxExempt: Value.absentIfNull(before['taxExempt'] as bool?),
            archived: Value.absentIfNull(before['archived'] as bool?),
            lowStockMilli: before.containsKey('lowStockMilli') ? Value(before['lowStockMilli'] as int?) : const Value.absent(),
          ),
        );
        if (before['units'] case final List<Object?> units) {
          final restored = [for (final u in units) ProductUnit.fromJson(u! as Map<String, Object?>)];
          final businessId = operation.accountId;
          // Units added by the discarded change go; the others get their old values back.
          await (_db.delete(_db.cachedProductUnits)
                ..where((u) => u.productId.equals(id) & u.id.isNotIn([for (final r in restored) r.id])))
              .go();
          await _writeUnits(businessId, id, restored);
        }
      case SyncedEntity.prices when before is Map<String, Object?>:
        if (before['existed'] == true) {
          await (_db.update(_db.cachedPrices)..where((p) => p.id.equals(id))).write(
            CachedPricesCompanion(priceSantim: Value(before['priceSantim'] as int?)),
          );
        } else {
          await (_db.delete(_db.cachedPrices)..where((p) => p.id.equals(id) & p.version.equals(0))).go();
        }
      case SyncedEntity.categories when isCreate:
        await (_db.delete(_db.cachedCategories)..where((c) => c.id.equals(id) & c.version.equals(0))).go();
      case SyncedEntity.categories when before is Map<String, Object?>:
        await (_db.update(_db.cachedCategories)..where((c) => c.id.equals(id))).write(
          CachedCategoriesCompanion(name: Value(before['name']! as String), archived: Value(before['archived']! as bool)),
        );
      case SyncedEntity.priceLevels when isCreate:
        await (_db.delete(_db.cachedPriceLevels)..where((l) => l.id.equals(id) & l.version.equals(0))).go();
      case SyncedEntity.priceLevels when before is Map<String, Object?>:
        await (_db.update(_db.cachedPriceLevels)..where((l) => l.id.equals(id))).write(
          CachedPriceLevelsCompanion(
            name: Value(before['name'] as String?),
            levelKey: Value(before['key'] as String?),
            archived: Value(before['archived']! as bool),
          ),
        );
      default:
    }
  }

  // ---- Internals ----

  Future<List<ProductUnit>> _units(String productId) async {
    final rows = await (_db.select(_db.cachedProductUnits)..where((u) => u.productId.equals(productId))).get();
    return sortUnits([
      for (final u in rows)
        ProductUnit(id: u.id, key: u.unitKey, name: u.name, factorMilli: u.factorMilli, isBase: u.isBase, sort: u.sort, archived: u.archived),
    ]);
  }

  Future<void> _writeUnits(String businessId, String productId, List<ProductUnit> units) async {
    for (final u in units) {
      await _db
          .into(_db.cachedProductUnits)
          .insertOnConflictUpdate(
            CachedProductUnitsCompanion.insert(
              id: u.id,
              businessId: businessId,
              productId: productId,
              unitKey: Value(u.key),
              name: Value(u.key == null ? u.name : null),
              factorMilli: u.factorMilli,
              isBase: u.isBase,
              sort: Value(u.sort),
              archived: Value(u.archived),
            ),
          );
    }
  }
}

bool _sameUnits(List<ProductUnit> a, List<ProductUnit> b) {
  if (a.length != b.length) return false;
  final byId = {for (final u in a) u.id: u};
  return b.every((u) => byId[u.id] == u);
}
