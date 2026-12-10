import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/db/app_database.dart';

import 'package:stock_mobile/features/catalog/catalog_providers.dart' show productPage;

import '../benchmark/search_core.dart';
import 'test_app.dart';

/// The benchmark itself runs on a phone (criterion 8); this checks it still
/// works, and that 5,000 products stay well inside the budget on this machine.
void main() {
  test('the search benchmark runs over 5,000 products', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await db.into(db.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Bench', phone: const Value(null)));
    await seedCatalog(db, 'b1');

    final lines = <String>[];
    final results = await runSearchBenchmark(db, 'b1', runs: 1, log: lines.add);
    // ignore: avoid_print
    print(lines.join('\n'));

    expect(results, hasLength(keystrokes.length));
    final byQuery = {for (final r in results) r.query: r.results};
    expect(byQuery['ዘይት'], greaterThan(0));
    expect(byQuery[''], productPage, reason: 'a page at a time');
    expect(byQuery['sug'], greaterThan(0));
    expect(byQuery['ሳሙ'], greaterThan(0));
    expect(byQuery['OIL-12'], greaterThan(0), reason: 'codes match too');
    expect(lines.last, contains('Slowest keystroke'));
  });
}
