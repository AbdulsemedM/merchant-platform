import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../db/app_database.dart';
import 'name_search.dart';
import 'price_id.dart';

/// Units the app lists, named in each person's language (slice 3 spec §4.3).
const unitKeys = ['piece', 'bottle', 'packet', 'carton', 'sack', 'kg', 'gram', 'litre', 'metre', 'dozen', 'bundle'];

/// Active price levels a business may have (§4.4).
const maxActivePriceLevels = 5;

/// The base unit's factor: quantities are thousandths of it (ADR 0002).
const baseFactor = 1000;

@immutable
class ProductUnit {
  const ProductUnit({
    required this.id,
    this.key,
    this.name,
    required this.factorMilli,
    required this.isBase,
    this.sort = 0,
    this.archived = false,
  });

  final String id;

  /// A unit from [unitKeys], or null with [name] set.
  final String? key;
  final String? name;
  final int factorMilli;
  final bool isBase;
  final int sort;
  final bool archived;

  ProductUnit copyWith({String? Function()? key, String? Function()? name, int? factorMilli, int? sort, bool? archived}) =>
      ProductUnit(
        id: id,
        key: key != null ? key() : this.key,
        name: name != null ? name() : this.name,
        factorMilli: factorMilli ?? this.factorMilli,
        isBase: isBase,
        sort: sort ?? this.sort,
        archived: archived ?? this.archived,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'key': key,
    'name': key == null ? name : null,
    'factorMilli': factorMilli,
    'isBase': isBase,
    'sort': sort,
    'archived': archived,
  };

  factory ProductUnit.fromJson(Map<String, Object?> json) => ProductUnit(
    id: json['id']! as String,
    key: json['key'] as String?,
    name: json['name'] as String?,
    factorMilli: json['factorMilli']! as int,
    isBase: json['isBase']! as bool,
    sort: (json['sort'] as int?) ?? 0,
    archived: (json['archived'] as bool?) ?? false,
  );

  @override
  bool operator ==(Object other) =>
      other is ProductUnit &&
      other.id == id &&
      other.key == key &&
      other.name == name &&
      other.factorMilli == factorMilli &&
      other.isBase == isBase &&
      other.sort == sort &&
      other.archived == archived;

  @override
  int get hashCode => Object.hash(id, key, name, factorMilli, isBase, sort, archived);
}

@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    this.categoryId,
    this.code,
    this.taxExempt = false,
    this.archived = false,
    required this.version,
    required this.units,
    this.lowStockMilli,
  });

  final String id;
  final String name;
  final String? categoryId;
  final String? code;
  final bool taxExempt;
  final bool archived;

  /// The server's version; 0 for a product added here and not sent yet.
  final int version;

  /// The base unit first, then the others in their order.
  final List<ProductUnit> units;

  /// Low stock at or below this, in thousandths of the base unit (slice 4 §3.4).
  final int? lowStockMilli;

  ProductUnit get baseUnit => units.firstWhere((u) => u.isBase);
  List<ProductUnit> get activeUnits => [for (final u in units) if (!u.archived) u];
}

@immutable
class Category {
  const Category({required this.id, required this.name, this.sort = 0, this.archived = false, required this.version});

  final String id;
  final String name;
  final int sort;
  final bool archived;
  final int version;
}

@immutable
class PriceLevel {
  const PriceLevel({required this.id, this.key, this.name, this.sort = 0, this.archived = false, required this.version});

  final String id;

  /// `retail` or `wholesale` until renamed, or null with [name] set.
  final String? key;
  final String? name;
  final int sort;
  final bool archived;
  final int version;
}

@immutable
class Price {
  const Price({
    required this.id,
    required this.productUnitId,
    required this.priceLevelId,
    this.locationId,
    this.priceSantim,
    required this.version,
  });

  final String id;
  final String productUnitId;
  final String priceLevelId;

  /// Null: the business price.
  final String? locationId;

  /// Santim; null when cleared.
  final int? priceSantim;
  final int version;
}

/// A business's sales tax (slice 3 spec §4.11).
@immutable
class Tax {
  const Tax({required this.name, required this.rateBp, required this.included});

  final String name;

  /// Basis points: 15% is 1500.
  final int rateBp;

  /// Prices already include it.
  final bool included;

  @override
  bool operator ==(Object other) => other is Tax && other.name == name && other.rateBp == rateBp && other.included == included;

  @override
  int get hashCode => Object.hash(name, rateBp, included);
}

/// The business settings the catalog follows.
@immutable
class CatalogSettings {
  const CatalogSettings({this.pricesPerLocation = false, this.tax});

  final bool pricesPerLocation;
  final Tax? tax;
}

/// The prices of one business, by id, with the rule for which one applies.
@immutable
class PriceBook {
  const PriceBook(this.byId, {this.pricesPerLocation = false});

  final Map<String, Price> byId;
  final bool pricesPerLocation;

  /// The business price of [unitId] at [levelId], or null.
  int? businessPrice(String unitId, String levelId) => byId[priceId(unitId, levelId, null)]?.priceSantim;

  /// [locationId]'s own price, or null.
  int? locationPrice(String unitId, String levelId, String locationId) =>
      byId[priceId(unitId, levelId, locationId)]?.priceSantim;

  /// The price that applies at [locationId] (§4.5): its own price when the
  /// business uses prices by location and it has one, else the business
  /// price, else none.
  int? applies(String unitId, String levelId, String? locationId) {
    if (pricesPerLocation && locationId != null) {
      final own = locationPrice(unitId, levelId, locationId);
      if (own != null) return own;
    }
    return businessPrice(unitId, levelId);
  }
}

/// Reads the catalog of a business from the phone's copy.
class CatalogStore {
  CatalogStore(this._db);

  final AppDatabase _db;

  /// Products whose name or code matches [query] (§4.8), in [categoryId]
  /// when given; names starting with the query first. At most [limit].
  Stream<List<Product>> watchProducts(String businessId, {String query = '', String? categoryId, bool archived = false, int? limit}) {
    final q = normalizeName(query);
    final code = query.trim().toUpperCase();
    final p = _db.cachedProducts;
    final select = _db.select(p)
      ..where((t) {
        var where = t.businessId.equals(businessId) & t.archived.equals(archived);
        if (categoryId != null) where &= t.categoryId.equals(categoryId);
        if (q.isNotEmpty) where &= t.nameNorm.like('%${_escape(q)}%', escapeChar: r'\') | t.code.like('${_escape(code)}%', escapeChar: r'\');
        return where;
      })
      ..orderBy([
        if (q.isNotEmpty) (t) => OrderingTerm.desc(t.nameNorm.like('${_escape(q)}%', escapeChar: r'\')),
        (t) => OrderingTerm.asc(t.nameNorm),
      ]);
    if (limit != null) select.limit(limit);
    return select.watch().asyncMap(withUnits);
  }

  Future<Product?> product(String id) async {
    final row = await (_db.select(_db.cachedProducts)..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return (await withUnits([row])).single;
  }

  /// Active products of [businessId] named like [name] (§4.6), other than [exceptId].
  Future<List<Product>> sameName(String businessId, String name, {String? exceptId}) async {
    final rows = await (_db.select(_db.cachedProducts)
          ..where(
            (p) => p.businessId.equals(businessId) & p.archived.equals(false) & p.nameNorm.equals(normalizeName(name)),
          ))
        .get();
    return withUnits([for (final r in rows) if (r.id != exceptId) r]);
  }

  /// Whether an active product of [businessId] other than [exceptId] has [code].
  Future<bool> codeTaken(String businessId, String code, {String? exceptId}) async {
    final rows = await (_db.select(_db.cachedProducts)
          ..where((p) => p.businessId.equals(businessId) & p.archived.equals(false) & p.code.equals(code)))
        .get();
    return rows.any((r) => r.id != exceptId);
  }

  /// Stores the settings the server just accepted; the business feed brings
  /// them to the other phones.
  Future<void> saveSettings(String businessId, CatalogSettings settings) =>
      (_db.update(_db.cachedBusinesses)..where((b) => b.id.equals(businessId))).write(
        CachedBusinessesCompanion(
          pricesPerLocation: Value(settings.pricesPerLocation),
          taxName: Value(settings.tax?.name),
          taxRateBp: Value(settings.tax?.rateBp),
          taxIncluded: Value(settings.tax?.included ?? true),
        ),
      );

  Stream<List<Category>> watchCategories(String businessId) => (_db.select(_db.cachedCategories)
        ..where((c) => c.businessId.equals(businessId))
        ..orderBy([(c) => OrderingTerm.asc(c.sort), (c) => OrderingTerm.asc(c.name)]))
      .watch()
      .map((rows) => [for (final r in rows) Category(id: r.id, name: r.name, sort: r.sort, archived: r.archived, version: r.version)]);

  Stream<List<PriceLevel>> watchPriceLevels(String businessId) => (_db.select(_db.cachedPriceLevels)
        ..where((l) => l.businessId.equals(businessId))
        ..orderBy([(l) => OrderingTerm.asc(l.sort), (l) => OrderingTerm.asc(l.id)]))
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            PriceLevel(id: r.id, key: r.levelKey, name: r.name, sort: r.sort, archived: r.archived, version: r.version),
        ],
      );

  Stream<CatalogSettings> watchSettings(String businessId) =>
      (_db.select(_db.cachedBusinesses)..where((b) => b.id.equals(businessId))).watchSingleOrNull().map(
        (b) => b == null
            ? const CatalogSettings()
            : CatalogSettings(
                pricesPerLocation: b.pricesPerLocation,
                tax: b.taxName == null || b.taxRateBp == null
                    ? null
                    : Tax(name: b.taxName!, rateBp: b.taxRateBp!, included: b.taxIncluded),
              ),
      );

  Stream<Map<String, Price>> watchPrices(String businessId) =>
      (_db.select(_db.cachedPrices)..where((p) => p.businessId.equals(businessId))).watch().map(
        (rows) => {
          for (final r in rows)
            r.id: Price(
              id: r.id,
              productUnitId: r.productUnitId,
              priceLevelId: r.priceLevelId,
              locationId: r.locationId,
              priceSantim: r.priceSantim,
              version: r.version,
            ),
        },
      );

  Future<List<Product>> withUnits(List<ProductRow> rows) async {
    if (rows.isEmpty) return const [];
    final units = await (_db.select(_db.cachedProductUnits)..where((u) => u.productId.isIn([for (final r in rows) r.id]))).get();
    final byProduct = <String, List<ProductUnit>>{};
    for (final u in units) {
      byProduct.putIfAbsent(u.productId, () => []).add(
        ProductUnit(
          id: u.id,
          key: u.unitKey,
          name: u.name,
          factorMilli: u.factorMilli,
          isBase: u.isBase,
          sort: u.sort,
          archived: u.archived,
        ),
      );
    }
    return [
      for (final r in rows)
        Product(
          id: r.id,
          name: r.name,
          categoryId: r.categoryId,
          code: r.code,
          taxExempt: r.taxExempt,
          archived: r.archived,
          version: r.version,
          units: sortUnits(byProduct[r.id] ?? const []),
          lowStockMilli: r.lowStockMilli,
        ),
    ];
  }
}

/// The base unit first, then by sort and size.
List<ProductUnit> sortUnits(Iterable<ProductUnit> units) => [...units]
  ..sort((a, b) {
    if (a.isBase != b.isBase) return a.isBase ? -1 : 1;
    final bySort = a.sort.compareTo(b.sort);
    return bySort != 0 ? bySort : a.factorMilli.compareTo(b.factorMilli);
  });

String _escape(String text) => text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
