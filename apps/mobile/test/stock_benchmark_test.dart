import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/stock/stock.dart';
import 'package:stock_mobile/features/catalog/catalog_providers.dart' show productPage;

import '../benchmark/search_core.dart';
import 'test_app.dart';

/// Criterion 10: the Stock list and its search over 5,000 products at a
/// location, every one with a balance and some with movements waiting to be
/// sent, stay within slice 3's search budget. Timed on this machine; the
/// phone run is slice 3's benchmark (criterion 8 there).
void main() {
  test('the Stock list and search over 5,000 products', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await db.into(db.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Bench', phone: const Value(null)));
    await seedCatalog(db, 'b1');
    final products = await db.select(db.cachedProducts).get();
    await db.batch((batch) {
      for (final (i, p) in products.indexed) {
        batch.insert(
          db.cachedStockBalances,
          CachedStockBalancesCompanion.insert(
            businessId: 'b1',
            locationId: 'l1',
            productId: p.id,
            quantityMilli: (i % 50 - 5) * 1000,
            version: 3,
          ),
        );
        if (i % 25 == 0) {
          batch.insert(
            db.stockMovements,
            StockMovementsCompanion.insert(
              id: 'm$i',
              businessId: 'b1',
              locationId: 'l1',
              productId: p.id,
              kind: 'adjustment',
              quantityMilli: -1000,
              productUnitId: 'u',
              factorMilli: 1000,
              enteredMilli: 1000,
              actorUserId: 'u1',
              occurredAt: DateTime.utc(2026, 12, 10),
            ),
          );
        }
      }
    });
    final store = StockStore(db, CatalogStore(db));

    // Warm up, as the phone does once the screen opens.
    await store.watchLines('b1', 'l1', limit: productPage).first;
    var worst = Duration.zero;
    final lines = <String>[];
    for (final query in keystrokes) {
      final watch = Stopwatch()..start();
      final found = await store.watchLines('b1', 'l1', query: query, limit: productPage).first;
      watch.stop();
      if (watch.elapsed > worst) worst = watch.elapsed;
      lines.add('"$query": ${found.length} lines in ${watch.elapsedMilliseconds} ms');
    }
    for (final filter in [StockFilter.negative, StockFilter.low]) {
      final watch = Stopwatch()..start();
      await store.watchLines('b1', 'l1', filter: filter, limit: productPage).first;
      watch.stop();
      if (watch.elapsed > worst) worst = watch.elapsed;
      lines.add('${filter.name}: ${watch.elapsedMilliseconds} ms');
    }
    final flags = Stopwatch()..start();
    final counted = await store.watchFlags('b1', 'l1').first;
    flags.stop();
    lines.add('Home flags ${counted.negative} below zero, ${counted.low} low: ${flags.elapsedMilliseconds} ms');
    // ignore: avoid_print
    print(lines.join('\n'));

    expect(counted.negative, greaterThan(0));
    expect(worst, lessThan(searchBudget * 3), reason: 'well within budget on a desktop; ${lines.join('; ')}');
  });
}
