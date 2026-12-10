import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/db/app_database.dart';

/// A phone on schema 3 (slice 2) updates to 4 (slice 3) and keeps its data.
void main() {
  test('schema 3 → 4 adds the catalog and the price and tax settings, and keeps the business', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('stock-migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/stock.sqlite');

    // A schema 3 database: today's, less what version 4 added.
    final v3 = AppDatabase(NativeDatabase(file));
    await v3.into(v3.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Almaz Trading', phone: const Value(null)));
    for (final table in ['cached_prices', 'cached_product_units', 'cached_products', 'cached_categories', 'cached_price_levels']) {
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
}
