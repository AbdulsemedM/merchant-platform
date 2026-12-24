import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/stock/stock.dart';

/// Takes away what version 7 added.
Future<void> dropVersion7(AppDatabase db) async {
  for (final column in ['city', 'address', 'tin']) {
    await db.customStatement('ALTER TABLE cached_businesses DROP COLUMN $column');
  }
}

/// Takes away what version 6 and later added.
Future<void> dropVersion6(AppDatabase db) async {
  await dropVersion7(db);
  for (final table in ['local_payments', 'local_return_lines', 'local_returns', 'local_sale_lines', 'local_sales', 'sale_counters', 'cart_lines', 'carts']) {
    await db.customStatement('DROP TABLE $table');
  }
}

/// Phones on older schemas update to today's and keep their data.
void main() {
  test('schema 3 → 4 adds the catalog and the price and tax settings, and keeps the business', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('stock-migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/stock.sqlite');

    // A schema 3 database: today's, less what version 4 added.
    final v3 = AppDatabase(NativeDatabase(file));
    await v3.into(v3.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Almaz Trading', phone: const Value(null)));
    await dropVersion6(v3);
    for (final table in [
      'stock_movements',
      'cached_stock_balances',
      'cached_prices',
      'cached_product_units',
      'cached_products',
      'cached_categories',
      'cached_price_levels',
    ]) {
      await v3.customStatement('DROP TABLE $table');
    }
    for (final column in ['prices_per_location', 'tax_name', 'tax_rate_bp', 'tax_included']) {
      await v3.customStatement('ALTER TABLE cached_businesses DROP COLUMN $column');
    }
    await v3.customStatement('PRAGMA user_version = 3');
    await v3.close();

    final v4 = AppDatabase(NativeDatabase(file));
    addTearDown(v4.close);
    final store = CatalogStore(v4);
    expect(await store.watchSettings('b1').first, isA<CatalogSettings>().having((s) => s.pricesPerLocation, 'by location', isFalse));
    expect((await store.watchSettings('b1').first).tax, isNull);
    expect((await v4.select(v4.cachedBusinesses).getSingle()).name, 'Almaz Trading');

    // The new tables work, with their search index.
    await v4.into(v4.cachedProducts).insert(
      CachedProductsCompanion.insert(id: 'p1', businessId: 'b1', name: 'ዘይት', nameNorm: 'ዘይት', version: 1),
    );
    await v4.into(v4.cachedProductUnits).insert(
      CachedProductUnitsCompanion.insert(id: 'u1', businessId: 'b1', productId: 'p1', unitKey: const Value('bottle'), factorMilli: 1000, isBase: true),
    );
    final found = await store.watchProducts('b1', query: 'ዘይ').first;
    expect(found.single.units.single.key, 'bottle');
    final indexes = await v4.customSelect("SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'cached_products_search'").get();
    expect(indexes, hasLength(1));

    await store.saveSettings('b1', const CatalogSettings(pricesPerLocation: true, tax: Tax(name: 'VAT', rateBp: 1500, included: true)));
    expect((await store.watchSettings('b1').first).tax?.rateBp, 1500);
  });

  test('schema 4 → 5 adds stock and the low-stock level, and keeps the catalog', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('stock-migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/stock.sqlite');

    // A schema 4 database: today's, less what version 5 added.
    final v4 = AppDatabase(NativeDatabase(file));
    await v4.into(v4.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Almaz Trading', phone: const Value(null)));
    await dropVersion6(v4);
    await v4.customStatement('DROP TABLE stock_movements');
    await v4.customStatement('DROP TABLE cached_stock_balances');
    await v4.customStatement('ALTER TABLE cached_products DROP COLUMN low_stock_milli');
    await v4.customStatement(
      "INSERT INTO cached_products (id, business_id, name, name_norm, version) VALUES ('p1', 'b1', 'ዘይት', 'ዘይት', 1)",
    );
    await v4.customStatement('PRAGMA user_version = 4');
    await v4.close();

    final v5 = AppDatabase(NativeDatabase(file));
    addTearDown(v5.close);
    final product = await v5.select(v5.cachedProducts).getSingle();
    expect(product.name, 'ዘይት');
    expect(product.lowStockMilli, isNull);
    final lines = await StockStore(v5, CatalogStore(v5)).watchLines('b1', 'shop').first;
    expect(lines.single.quantityMilli, 0);
    expect(lines.single.hasStock, isFalse);
  });

  test('schema 5 → 6 adds the cart, sales and their numbers, and keeps the stock', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('stock-migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/stock.sqlite');

    // A schema 5 database: today's, less what version 6 added.
    final v5 = AppDatabase(NativeDatabase(file));
    await v5.into(v5.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Almaz Trading', phone: const Value(null)));
    await v5.into(v5.cachedStockBalances).insert(
      CachedStockBalancesCompanion.insert(businessId: 'b1', locationId: 'shop', productId: 'p1', quantityMilli: 5000, version: 1),
    );
    await dropVersion6(v5);
    await v5.customStatement('PRAGMA user_version = 5');
    await v5.close();

    final v6 = AppDatabase(NativeDatabase(file));
    addTearDown(v6.close);
    expect((await v6.select(v6.cachedStockBalances).getSingle()).quantityMilli, 5000);

    // The same tables and indexes as on a new phone; columns added to an old table are written differently.
    Future<List<String>> schema(AppDatabase db) async => [
      for (final row in await db
          .customSelect("SELECT sql FROM sqlite_master WHERE sql IS NOT NULL AND name <> 'cached_businesses' ORDER BY name")
          .get())
        row.read<String>('sql'),
    ];
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    expect(await schema(v6), await schema(fresh));
  });

  test('schema 6 → 7 adds the city, address and TIN, and keeps the business and its settings', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('stock-migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/stock.sqlite');
    final v6 = AppDatabase(NativeDatabase(file));
    await v6.into(v6.cachedBusinesses).insert(
      CachedBusinessesCompanion.insert(id: 'b1', name: 'Almaz Trading', phone: const Value('+251911223344'), taxName: const Value('VAT'), taxRateBp: const Value(1500)),
    );
    await dropVersion7(v6);
    await v6.customStatement('PRAGMA user_version = 6');
    await v6.close();

    final v7 = AppDatabase(NativeDatabase(file));
    addTearDown(v7.close);
    final business = await v7.select(v7.cachedBusinesses).getSingle();
    expect((business.name, business.phone, business.taxName, business.taxRateBp), ('Almaz Trading', '+251911223344', 'VAT', 1500));
    expect((business.city, business.address, business.tin), (null, null, null));

    Future<List<(String, String, bool, String?)>> columns(AppDatabase db) async => [
      for (final c in await db.customSelect('PRAGMA table_info(cached_businesses)').get())
        (c.read<String>('name'), c.read<String>('type'), c.read<bool>('notnull'), c.read<String?>('dflt_value')),
    ];
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    expect(await columns(v7), await columns(fresh));
  });
}
