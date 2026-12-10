// The product search benchmark (slice 3 spec §8, criterion 8): the query the
// Products screen runs, timed per keystroke over a catalog of 5,000
// products. `search_benchmark.dart` runs it on a phone; the test runs it on
// a small catalog to check it still works.
import 'package:drift/drift.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/catalog/name_search.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/features/catalog/catalog_providers.dart' show productPage;

/// The target: results within this of each keystroke on a 2 GB phone.
const searchBudget = Duration(milliseconds: 150);

/// What a merchant types, one keystroke at a time.
const keystrokes = ['', 'ዘ', 'ዘይ', 'ዘይት', 'ሳ', 'ሳሙ', 's', 'su', 'sug', 'suga', 'OIL-', 'OIL-12'];

const _amharic = ['ዘይት', 'ሳሙና', 'ስኳር', 'ዱቄት', 'ሩዝ', 'ፓስታ', 'ሻይ', 'ቡና', 'ጨው', 'በርበሬ', 'ሠራዊት', 'ሐበሻ'];
const _latin = ['Sugar', 'Oil', 'Soap', 'Flour', 'Rice', 'Pasta', 'Tea', 'Coffee', 'Salt', 'Biscuit', 'Café', 'Juice'];
const _sizes = ['1 ሊትር', '5 ሊትር', '500 ግ', '1 ኪ.ግ', '250 g', '2 kg', 'small', 'large'];

/// Fills [db] with [count] products of [businessId], each with two units,
/// as a pull would. The business must exist.
Future<void> seedCatalog(AppDatabase db, String businessId, {int count = 5000}) => db.batch((batch) {
  for (var i = 0; i < count; i++) {
    final words = i.isEven ? _amharic : _latin;
    final name = '${words[(i ~/ 2) % words.length]} ${_sizes[(i ~/ 24) % _sizes.length]} ${i ~/ 192}';
    final id = 'bench-$i';
    batch.insert(
      db.cachedProducts,
      CachedProductsCompanion.insert(
        id: id,
        businessId: businessId,
        name: name,
        nameNorm: normalizeName(name),
        code: Value(i % 3 == 0 ? 'OIL-$i' : null),
        version: 1,
      ),
    );
    batch.insertAll(db.cachedProductUnits, [
      CachedProductUnitsCompanion.insert(id: '$id-a', businessId: businessId, productId: id, unitKey: const Value('piece'), factorMilli: 1000, isBase: true),
      CachedProductUnitsCompanion.insert(id: '$id-b', businessId: businessId, productId: id, unitKey: const Value('carton'), factorMilli: 12000, isBase: false, sort: const Value(1)),
    ]);
  }
});

typedef KeystrokeResult = ({String query, int results, Duration took});

/// Runs each keystroke's search [runs] times and keeps the slowest.
Future<List<KeystrokeResult>> runSearchBenchmark(
  AppDatabase db,
  String businessId, {
  int runs = 3,
  required void Function(String line) log,
}) async {
  final store = CatalogStore(db);
  // The first query pays for opening the file and preparing statements.
  await store.watchProducts(businessId, query: 'x', limit: productPage).first;
  final results = <KeystrokeResult>[];
  for (final query in keystrokes) {
    var slowest = Duration.zero;
    var count = 0;
    for (var r = 0; r < runs; r++) {
      final watch = Stopwatch()..start();
      // As the Products screen asks: the first page.
      final found = await store.watchProducts(businessId, query: query, limit: productPage).first;
      watch.stop();
      count = found.length;
      if (watch.elapsed > slowest) slowest = watch.elapsed;
    }
    results.add((query: query, results: count, took: slowest));
    log('"$query": ${count == productPage ? 'a page of $count' : '$count'} products in ${slowest.inMilliseconds} ms');
  }
  final worst = results.map((r) => r.took).reduce((a, b) => a > b ? a : b);
  log(worst <= searchBudget
      ? 'Slowest keystroke ${worst.inMilliseconds} ms: within ${searchBudget.inMilliseconds} ms'
      : 'Slowest keystroke ${worst.inMilliseconds} ms: OVER ${searchBudget.inMilliseconds} ms');
  return results;
}
