import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/catalog/price_id.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';
import 'package:synclane/synclane.dart' show SyncHttpMethod;

import 'test_app.dart';

// Slice 3 (catalog) on the phone: the acceptance criteria of
// docs/slices/03-catalog.md §10 that the app proves.

Future<FakeApi> pumpAs(WidgetTester tester, {FakeApi? api, String language = 'en', AppDatabase? db, BusinessAccess? access}) {
  final fake = api ?? FakeApi();
  if (access != null) fake.accessResult = access;
  return pumpApp(tester, setUpPrefs(language), session: signedIn, pins: {'u1': '1111'}, unlocked: 'u1', api: fake, db: db);
}

/// The same server seen from a second phone: its own app and database.
Future<void> pumpOtherPhone(WidgetTester tester, FakeApi api) async {
  // A fresh tree: the first phone's widgets keep nothing.
  await tester.pumpWidget(const SizedBox());
  await pumpAs(tester, api: api, db: memoryDatabase());
}

AppLocalizations l10nFor(String language) => lookupAppLocalizations(Locale(language));

Future<void> choose(WidgetTester tester, String key, String item) async {
  await tap(tester, key);
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).first);
  await tester.pumpAndSettle();
}

Future<void> backHome(WidgetTester tester) async {
  while (find.byKey(const ValueKey('home-business-name')).evaluate().isEmpty) {
    await goBack(tester);
  }
}

/// Settings → Sync → Sync now, then back Home.
Future<void> syncNow(WidgetTester tester) async {
  await backHome(tester);
  await tester.tap(find.byIcon(Icons.settings));
  await tester.pumpAndSettle();
  await tap(tester, 'settings-sync');
  await tap(tester, 'sync-now');
  await backHome(tester);
}

/// A manager by template, without `products.manage` (a personal change).
final pricesOnly = BusinessAccess(
  membershipId: 'm2',
  businessWideRole: 'manager',
  permissionsByLocation: {
    'l1': {for (final p in overridablePermissions) if (p != 'products.manage') p},
  },
  deviceCode: 'D02',
);

const cashier = BusinessAccess(
  membershipId: 'm3',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {'sales.create', 'stock.view'},
  },
  deviceCode: 'D03',
);

/// ዘይት 1 ሊትር: bottles, and cartons of 12, on the server.
void seedOil(FakeApi api, {String name = 'ዘይት 1 ሊትር', String id = 'p1', bool archived = false}) {
  api.sync.catalog[SyncedEntity.products]![id] = {
    'id': id,
    'name': name,
    'categoryId': null,
    'code': null,
    'taxExempt': false,
    'archived': archived,
    'version': 1,
    'units': [
      {'id': '$id-bottle', 'key': 'bottle', 'name': null, 'factorMilli': 1000, 'isBase': true, 'sort': 0, 'archived': false},
      {'id': '$id-carton', 'key': 'carton', 'name': null, 'factorMilli': 12000, 'isBase': false, 'sort': 1, 'archived': false},
    ],
  };
}

void seedPrice(FakeApi api, String unitId, String levelId, int? santim, {String? locationId, int version = 1}) {
  final id = priceId(unitId, levelId, locationId);
  api.sync.catalog[SyncedEntity.prices]![id] = {
    'id': id,
    'productUnitId': unitId,
    'priceLevelId': levelId,
    'locationId': locationId,
    'priceSantim': santim,
    'version': version,
  };
}

/// The chip of [unitId] at [levelId] on the Prices screen.
String chip(String unitId, String levelId) => 'price-$unitId-$levelId';

/// The text a price chip shows.
Finder chipText(String level, String amount) => find.text('$level  $amount', findRichText: true);

/// Opens the price dialog of a chip, types [amount] and saves.
Future<void> setPriceOnScreen(WidgetTester tester, String chipKey, String amount) async {
  await tap(tester, chipKey);
  await enter(tester, 'price-input', amount);
  await tap(tester, 'price-save');
}

void main() {
  testWidgets('criterion 1: added offline with two units and prices at two levels, shown at once, sent once', (tester) async {
    final l10n = l10nFor('en');
    final api = await pumpAs(tester);
    api.sync.offline = true;

    await tap(tester, 'home-products');
    await tap(tester, 'product-add');
    await enter(tester, 'product-name', 'ዘይት 1 ሊትር');
    await choose(tester, 'unit-key-0', l10n.unitBottle);
    await tap(tester, 'unit-add');
    await enter(tester, 'unit-factor-1', '12');
    expect(find.text(l10n.unitEquation(l10n.unitCarton, '12', l10n.unitBottle)), findsOneWidget);
    await enter(tester, 'price-u0-l0', '95');
    await enter(tester, 'price-u0-l1', '92');
    await enter(tester, 'price-u1-l1', '1,080');
    await tap(tester, 'product-save');

    expect(find.text('ዘይት 1 ሊትር'), findsOneWidget, reason: 'saved on the phone at once');
    expect(api.sync.catalog[SyncedEntity.products], isEmpty, reason: 'nothing reaches the server while offline');

    api.sync.offline = false;
    await syncNow(tester);
    await syncNow(tester);

    final writes = [for (final w in api.sync.writes) '${w.method.name} ${w.path.split('/').skip(3).first}'];
    expect(writes, ['post products', 'put prices', 'put prices', 'put prices'], reason: 'the product first, each change once');
    final product = api.sync.catalog[SyncedEntity.products]!.values.single;
    expect(product['name'], 'ዘይት 1 ሊትር');
    final units = product['units']! as List<Object?>;
    expect([for (final u in units.cast<Map<String, Object?>>()) (u['key'], u['factorMilli'], u['isBase'])], [
      ('bottle', 1000, true),
      ('carton', 12000, false),
    ]);
    final prices = api.sync.catalog[SyncedEntity.prices]!.values.toList();
    expect({for (final p in prices) (p['priceLevelId'], p['priceSantim'])}, {('pl-retail', 9500), ('pl-wholesale', 9200), ('pl-wholesale', 108000)});
    expect(find.byKey(const ValueKey('sync-indicator')), findsNothing);

    // Another phone gets it with its next sync.
    await pumpOtherPhone(tester, api);
    await tap(tester, 'home-products');
    expect(find.text('ዘይት 1 ሊትር'), findsOneWidget);
  });

  testWidgets('Save and add another starts the next product with the same units', (tester) async {
    final l10n = l10nFor('en');
    await pumpAs(tester);
    await tap(tester, 'home-products');
    await tap(tester, 'product-add');
    await enter(tester, 'product-name', 'Oil 1 L');
    await choose(tester, 'unit-key-0', l10n.unitBottle);
    await tap(tester, 'unit-add');
    await enter(tester, 'unit-factor-1', '12');
    await tap(tester, 'product-save-add');

    expect(find.text(l10n.newProductTitle), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('product-name'))).controller!.text, isEmpty);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('unit-factor-1'))).controller!.text, '12');
    expect(find.text(l10n.unitBottle), findsWidgets);
  });

  testWidgets('a name another product has is allowed after a warning', (tester) async {
    final l10n = l10nFor('en');
    final api = FakeApi();
    seedOil(api, name: 'Sugar');
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');
    await tap(tester, 'product-add');
    await enter(tester, 'product-name', 'sugar');
    await tap(tester, 'product-save');
    expect(find.text(l10n.productSameName('sugar')), findsOneWidget);
    await tap(tester, 'product-save-anyway');
    expect(find.text('sugar'), findsOneWidget);
    expect(find.text('Sugar'), findsOneWidget);
  });

  testWidgets('the base unit is chosen once (criterion 2)', (tester) async {
    final api = FakeApi();
    seedOil(api);
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');
    await tap(tester, 'product-p1');
    final base = tester.widget<DropdownButton<String>>(
      find.descendant(of: find.byKey(const ValueKey('unit-key-0')), matching: find.byType(DropdownButton<String>)),
    );
    expect(base.onChanged, isNull, reason: 'the form does not offer replacing it');
    expect(find.byKey(const ValueKey('unit-remove-0')), findsNothing, reason: 'nor archiving it');
  });

  testWidgets('criterion 3: prices.change without products.manage changes prices, never products', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedPrice(api, 'p1-bottle', 'pl-retail', 9500);
    await pumpAs(tester, api: api, access: pricesOnly);
    await tap(tester, 'home-products');
    expect(find.byKey(const ValueKey('product-add')), findsNothing);

    // The form: units and name read-only, prices editable.
    await tap(tester, 'product-p1');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('product-name'))).enabled, isFalse);
    expect(find.byKey(const ValueKey('unit-add')), findsNothing);
    expect(find.byKey(const ValueKey('product-save-add')), findsNothing);
    await enter(tester, 'price-u0-l0', '97');
    await tap(tester, 'product-save');

    // And the Prices screen.
    await tap(tester, 'products-prices');
    await setPriceOnScreen(tester, chip('p1-carton', 'pl-wholesale'), '1,100');
    await syncNow(tester);

    expect({for (final w in api.sync.writes) w.method}, {SyncHttpMethod.put}, reason: 'no product write');
    expect(api.sync.catalog[SyncedEntity.prices]![priceId('p1-bottle', 'pl-retail', null)]!['priceSantim'], 9700);
    expect(api.sync.catalog[SyncedEntity.prices]![priceId('p1-carton', 'pl-wholesale', null)]!['priceSantim'], 110000);
  });

  testWidgets('criterion 3: a cashier sees products and prices and changes neither', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedPrice(api, 'p1-bottle', 'pl-retail', 9500);
    await pumpAs(tester, api: api, access: cashier);
    await tap(tester, 'home-products');
    expect(find.byKey(const ValueKey('product-add')), findsNothing);
    expect(find.byKey(const ValueKey('products-prices')), findsNothing);
    await tap(tester, 'product-p1');
    await reveal(tester, 'price-u0-l0');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('price-u0-l0'))).enabled, isFalse);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('price-u0-l0'))).controller!.text, '95.00');
    expect(find.byKey(const ValueKey('product-save')), findsNothing);
  });

  testWidgets('criterion 4: a stale price edit keeps the server price and tells the person', (tester) async {
    final l10n = l10nFor('en');
    final api = FakeApi();
    seedOil(api);
    seedPrice(api, 'p1-bottle', 'pl-retail', 9500);
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');
    await tap(tester, 'products-prices');

    // A manager changes it online while this phone is offline.
    api.sync.offline = true;
    seedPrice(api, 'p1-bottle', 'pl-retail', 9900, version: 2);
    await setPriceOnScreen(tester, chip('p1-bottle', 'pl-retail'), '98');
    expect(chipText(l10n.levelRetail, '98.00'), findsOneWidget, reason: 'shown at once');

    api.sync.offline = false;
    await syncNow(tester);
    final put = api.sync.writes.single;
    expect(put.headers['If-Match'], '1');
    expect(find.text(l10n.syncPriceConflictNotice('ዘይት 1 ሊትር', l10n.unitBottle, l10n.levelRetail)), findsOneWidget);
    expect(api.sync.catalog[SyncedEntity.prices]![priceId('p1-bottle', 'pl-retail', null)]!['priceSantim'], 9900);

    await tap(tester, 'home-products');
    await tap(tester, 'products-prices');
    expect(chipText(l10n.levelRetail, '99.00'), findsOneWidget, reason: "the server's price");
  });

  testWidgets('criterion 5: two phones set the same price offline: one record, the second is told', (tester) async {
    final l10n = l10nFor('en');
    final api = FakeApi();
    seedOil(api);
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');
    await tap(tester, 'products-prices');

    api.sync.offline = true;
    await setPriceOnScreen(tester, chip('p1-carton', 'pl-wholesale'), '1,080');
    // The other phone's arrived first, under the same id.
    seedPrice(api, 'p1-carton', 'pl-wholesale', 107000);

    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.writes.single.headers['If-Match'], '0', reason: 'the phone knew of no price');
    expect(api.sync.catalog[SyncedEntity.prices], hasLength(1));
    expect(api.sync.catalog[SyncedEntity.prices]!.values.single['priceSantim'], 107000);
    expect(find.text(l10n.syncPriceConflictNotice('ዘይት 1 ሊትር', l10n.unitCarton, l10n.levelWholesale)), findsOneWidget);
  });

  testWidgets('criterion 7: typing ሰ finds a name written with ሠ; codes match from the start', (tester) async {
    final l10n = l10nFor('en');
    final api = FakeApi();
    seedOil(api, name: 'ሠራዊት ሳሙና', id: 'p1');
    seedOil(api, name: 'Café Latte', id: 'p2');
    seedOil(api, name: 'ዘይት', id: 'p3');
    api.sync.catalog[SyncedEntity.products]!['p3']!['code'] = 'OIL-1';
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');

    await enter(tester, 'products-search', 'ሰራ');
    expect(find.text('ሠራዊት ሳሙና'), findsOneWidget);
    expect(find.text('ዘይት'), findsNothing);

    await enter(tester, 'products-search', 'CAFE');
    expect(find.text('Café Latte'), findsOneWidget);

    await enter(tester, 'products-search', 'oil');
    expect(find.text('ዘይት'), findsOneWidget);

    await enter(tester, 'products-search', 'zzz');
    expect(find.text(l10n.productsNoMatch), findsOneWidget);
  });

  testWidgets('criterion 9: archived products are hidden, still pulled, and can be restored', (tester) async {
    final api = FakeApi();
    seedOil(api, name: 'Old soap', id: 'p1', archived: true);
    seedOil(api, name: 'Oil', id: 'p2');
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');
    expect(find.text('Oil'), findsOneWidget);
    expect(find.text('Old soap'), findsNothing);
    await enter(tester, 'products-search', 'soap');
    expect(find.text('Old soap'), findsNothing, reason: 'nor in search');

    await tap(tester, 'products-archived');
    expect(find.text('Old soap'), findsOneWidget, reason: 'pulled, behind the filter');
    await tap(tester, 'product-p1');
    await tap(tester, 'product-archive');
    await tap(tester, 'products-archived');
    await enter(tester, 'products-search', '');
    expect(find.text('Old soap'), findsOneWidget, reason: 'restored');

    await syncNow(tester);
    expect(api.sync.catalog[SyncedEntity.products]!['p1']!['archived'], isFalse);
  });

  testWidgets("criterion 10: a location's own price replaces the business price; clearing goes back", (tester) async {
    final l10n = l10nFor('en');
    final api = FakeApi();
    seedOil(api);
    seedPrice(api, 'p1-bottle', 'pl-retail', 9500);
    await pumpAs(tester, api: api);

    // The owner turns on prices by location.
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-prices-tax');
    await tap(tester, 'prices-per-location');
    await tap(tester, 'pricing-save');
    expect(api.writes.last['pricesPerLocation'], isTrue);

    await backHome(tester);
    await tap(tester, 'home-products');
    await tap(tester, 'products-prices');
    await choose(tester, 'prices-location', 'Merkato shop');
    expect(chipText(l10n.levelRetail, '95.00'), findsOneWidget, reason: 'the business price, in grey');

    await setPriceOnScreen(tester, chip('p1-bottle', 'pl-retail'), '98');
    expect(chipText(l10n.levelRetail, '98.00'), findsOneWidget);
    await choose(tester, 'prices-location', l10n.pricesAllLocations);
    expect(chipText(l10n.levelRetail, '95.00'), findsOneWidget, reason: 'the business price is unchanged');

    await choose(tester, 'prices-location', 'Merkato shop');
    await tap(tester, chip('p1-bottle', 'pl-retail'));
    await tap(tester, 'price-clear');
    expect(chipText(l10n.levelRetail, '95.00'), findsOneWidget, reason: 'cleared: back to the business price');

    await syncNow(tester);
    final local = api.sync.catalog[SyncedEntity.prices]![priceId('p1-bottle', 'pl-retail', 'l1')]!;
    expect(local['locationId'], 'l1');
    expect(local['priceSantim'], isNull);
    expect(local['version'], 2, reason: 'set, then cleared');
  });

  testWidgets('criterion 12: the tax shows next to prices, not for an exempt product; bad rates are refused', (tester) async {
    final l10n = l10nFor('en');
    final api = FakeApi();
    seedOil(api, name: 'Oil', id: 'p1');
    seedOil(api, name: 'Bread', id: 'p2');
    api.sync.catalog[SyncedEntity.products]!['p2']!['taxExempt'] = true;
    await pumpAs(tester, api: api);

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-prices-tax');
    await tap(tester, 'tax-on');
    await enter(tester, 'tax-name', 'VAT');
    for (final bad in ['15.555', '101']) {
      await enter(tester, 'tax-rate', bad);
      await tap(tester, 'pricing-save');
      expect(find.text(l10n.taxRateInvalid), findsOneWidget, reason: bad);
    }
    expect(api.writes, isEmpty);
    await enter(tester, 'tax-rate', '15');
    await tap(tester, 'pricing-save');
    expect(api.writes.single['tax'], (name: 'VAT', rateBp: 1500, included: true));

    await backHome(tester);
    await tap(tester, 'home-products');
    await tap(tester, 'products-prices');
    expect(find.text(l10n.priceTaxIncluded('VAT')), findsOneWidget, reason: 'on Oil, not on Bread');

    // Another phone pulls it.
    await pumpOtherPhone(tester, api);
    await tap(tester, 'home-products');
    await tap(tester, 'product-p1');
    expect(find.byKey(const ValueKey('product-tax-exempt')), findsOneWidget);
    await reveal(tester, 'product-tax-note');
    expect(find.text(l10n.priceTaxIncluded('VAT')), findsOneWidget);
  });

  testWidgets('categories: added, used as a filter, archived', (tester) async {
    final api = FakeApi();
    seedOil(api, name: 'Oil', id: 'p1');
    await pumpAs(tester, api: api);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-categories');
    await tap(tester, 'category-add');
    await enter(tester, 'name-input', 'Cooking');
    await tap(tester, 'name-save');
    expect(find.text('Cooking'), findsOneWidget);
    final categoryId = api.sync.catalog[SyncedEntity.categories]!.keys.single;

    await backHome(tester);
    await tap(tester, 'home-products');
    await tap(tester, 'product-p1');
    await choose(tester, 'product-category', 'Cooking');
    await tap(tester, 'product-save');
    await tap(tester, 'category-chip-$categoryId');
    expect(find.text('Oil'), findsOneWidget);

    await syncNow(tester);
    expect(api.sync.catalog[SyncedEntity.products]!['p1']!['categoryId'], categoryId);
  });

  testWidgets('price levels: the last one cannot be archived, and at most 5 are in use', (tester) async {
    final l10n = l10nFor('en');
    final api = await pumpAs(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-price-levels');
    for (final name in ['Agent', 'Hotel', 'Staff']) {
      await tap(tester, 'level-add');
      await enter(tester, 'name-input', name);
      await tap(tester, 'name-save');
    }
    expect(find.text(l10n.priceLevelLimit(5)), findsOneWidget);
    expect(find.byKey(const ValueKey('level-add')), findsNothing);

    for (final id in [...api.sync.catalog[SyncedEntity.priceLevels]!.keys]) {
      final archive = find.descendant(of: find.byKey(ValueKey('level-$id')), matching: find.text(l10n.archiveAction));
      if (archive.evaluate().isNotEmpty) {
        await tester.tap(archive);
        await tester.pumpAndSettle();
      }
    }
    expect(find.text(l10n.archiveAction), findsNothing, reason: 'the last level in use is kept');
    expect(find.text(l10n.restoreAction), findsNWidgets(4));
  });

  testWidgets('a long list reads the next page as the person scrolls to its end', (tester) async {
    final api = FakeApi();
    for (var i = 0; i < 230; i++) {
      seedOil(api, name: 'Product ${i.toString().padLeft(3, '0')}', id: 'p$i');
    }
    await pumpAs(tester, api: api);
    await tap(tester, 'home-products');
    expect(find.text('Product 000'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Product 229'), 600, scrollable: find.byType(Scrollable).last, maxScrolls: 400);
    expect(find.text('Product 229'), findsOneWidget);
  });

  for (final language in ['am', 'om', 'en']) {
    testWidgets('criteria 6 and 13 [$language]: products and prices in the person\'s language, amounts without floating point', (tester) async {
      final l10n = l10nFor(language);
      final api = FakeApi();
      seedOil(api);
      await pumpAs(tester, api: api, language: language);

      await tap(tester, 'home-products');
      expect(find.text(l10n.productsTitle), findsOneWidget);
      expect(find.text('${l10n.unitBottle} · ${l10n.unitCarton} (12)'), findsOneWidget);

      await tap(tester, 'product-add');
      expect(find.text(l10n.newProductTitle), findsOneWidget);
      expect(find.text(l10n.unitsLabel), findsOneWidget);
      await enter(tester, 'price-u0-l0', '1.234');
      expect(find.text(l10n.levelRetail), findsWidgets);
      await tap(tester, 'product-save');
      await reveal(tester, 'price-u0-l0');
      expect(find.text(l10n.priceInvalid), findsOneWidget);
      await reveal(tester, 'product-name');
      expect(find.text(l10n.errorRequired), findsOneWidget);
      await goBack(tester);

      await tap(tester, 'products-prices');
      expect(find.text(l10n.pricesTitle), findsOneWidget);
      await tap(tester, chip('p1-carton', 'pl-wholesale'));
      expect(find.text(l10n.priceDialogTitle('ዘይት 1 ሊትር', l10n.unitCarton, l10n.levelWholesale)), findsOneWidget);
      await enter(tester, 'price-input', '1,080.505');
      await tap(tester, 'price-save');
      expect(find.text(l10n.priceInvalid), findsOneWidget);
      await enter(tester, 'price-input', '1,080.50');
      await tap(tester, 'price-save');
      expect(chipText(l10n.levelWholesale, '1,080.50'), findsOneWidget);

      await syncNow(tester);
      expect(api.sync.catalog[SyncedEntity.prices]!.values.single['priceSantim'], 108050);
    });
  }
}
