import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/app/localization/app_settings.dart';
import 'package:stock_mobile/app/session/sync_providers.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'test_app.dart';

// Slice 4 (stock) on the phone: the acceptance criteria of
// docs/slices/04-inventory.md §10 that the app proves.

Future<FakeApi> pumpAs(WidgetTester tester, {FakeApi? api, String language = 'en', AppDatabase? db, BusinessAccess? access}) {
  final fake = api ?? FakeApi();
  if (access != null) fake.accessResult = access;
  return pumpApp(tester, setUpPrefs(language), session: signedIn, pins: {'u1': '1111'}, unlocked: 'u1', api: fake, db: db);
}

AppLocalizations l10nFor(String language) => lookupAppLocalizations(Locale(language));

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

/// ዘይት 1 ሊትር: bottles, and cartons of 12, on the server.
void seedOil(FakeApi api, {String id = 'p1', String name = 'ዘይት 1 ሊትር', int? lowStockMilli}) {
  api.sync.catalog[SyncedEntity.products]![id] = {
    'id': id,
    'name': name,
    'categoryId': null,
    'code': null,
    'taxExempt': false,
    'archived': false,
    'lowStockMilli': lowStockMilli,
    'version': 1,
    'units': [
      {'id': '$id-bottle', 'key': 'bottle', 'name': null, 'factorMilli': 1000, 'isBase': true, 'sort': 0, 'archived': false},
      {'id': '$id-carton', 'key': 'carton', 'name': null, 'factorMilli': 12000, 'isBase': false, 'sort': 1, 'archived': false},
    ],
  };
}

/// Opening stock on the server, as another phone entered it.
void seedOpening(FakeApi api, String productId, int quantityMilli) {
  api.sync.moveElsewhere('l1', productId, quantityMilli);
  api.sync.stockMovements.last['kind'] = 'opening';
  api.sync.stockMovements.last['reason'] = null;
}

/// Home → Stock.
Future<void> openStock(WidgetTester tester) async {
  await backHome(tester);
  await tap(tester, 'home-stock');
}

/// The quantity a line of the Stock list shows.
Finder lineShows(String productId, String text) => find.descendant(of: find.byKey(ValueKey('stock-$productId')), matching: find.text(text));

/// Picks [item] from the dropdown with [key].
Future<void> choose(WidgetTester tester, Finder dropdown, String item) async {
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

const cashier = BusinessAccess(
  membershipId: 'm3',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {'sales.create', 'stock.view'},
  },
  deviceCode: 'D03',
);

void main() {
  testWidgets('criterion 1: opening stock in cartons, offline, shown at once in bottles and cartons, sent once', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOil(api, id: 'p2', name: 'ስኳር');
    await pumpAs(tester, api: api);
    await syncNow(tester);
    api.sync.offline = true;

    await openStock(tester);
    expect(find.text('Not synced yet'), findsNothing);
    await tap(tester, 'stock-opening');
    await enter(tester, 'opening-quantity-p1', '2.5');
    await choose(tester, find.byKey(const ValueKey('opening-unit-p1')), 'carton (12)');
    await enter(tester, 'opening-cost-p1', '1050');
    await tap(tester, 'opening-save');

    // On this phone at once: 30 bottles = 2 cartons and 6 bottles.
    expect(lineShows('p1', '30 bottle'), findsOneWidget);
    expect(lineShows('p1', '2 carton 6 bottle'), findsOneWidget);
    expect(lineShows('p2', '0 bottle'), findsOneWidget);

    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.stockMovements, hasLength(1));
    expect(api.sync.stockMovements.single, containsPair('enteredMilli', 2500));
    expect(api.sync.stockMovements.single, containsPair('unitCostSantim', 105000));
    expect(api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', 30000));

    // After the pull, the server's balance and this phone's movement aren't added twice.
    await openStock(tester);
    expect(lineShows('p1', '30 bottle'), findsOneWidget);

    // A second sync sends nothing again.
    final writes = api.sync.writes.length;
    await syncNow(tester);
    expect(api.sync.writes.length, writes);
  });

  testWidgets('criteria 2 and 3: an adjustment out and one in; below zero is flagged on Home', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 5000);
    await pumpAs(tester, api: api);
    await syncNow(tester);

    await openStock(tester);
    expect(lineShows('p1', '5 bottle'), findsOneWidget);
    await tap(tester, 'stock-p1');
    await tap(tester, 'stock-adjust');
    // Out is the default; damaged.
    await enter(tester, 'adjust-quantity', '1');
    await choose(tester, find.byKey(const ValueKey('adjust-reason-out')), 'Damaged');
    await choose(tester, find.byKey(const ValueKey('adjust-unit')), 'carton (12)');
    await tap(tester, 'adjust-save');
    expect(find.text('-7 bottle'), findsOneWidget);

    // Another phone found 2 bottles meanwhile.
    api.sync.moveElsewhere('l1', 'p1', 2000);
    await syncNow(tester);
    expect(api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', -5000));
    await reveal(tester, 'home-stock-negative');
    expect(find.byKey(const ValueKey('home-stock-negative')), findsOneWidget);
    expect(find.text('1 product below zero'), findsOneWidget);

    await tap(tester, 'home-stock-negative');
    expect(lineShows('p1', '-5 bottle'), findsOneWidget);
    await tap(tester, 'stock-p1');
    // The history: both adjustments, with reason and person.
    expect(find.text('Damaged'), findsOneWidget);
    expect(find.text('Found'), findsOneWidget);
    expect(find.textContaining('Almaz'), findsWidgets);
  });

  testWidgets('§9: a reason is needed, Other needs a note, and a quantity of 0 is refused', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 1000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    await openStock(tester);
    await tap(tester, 'stock-p1');
    await tap(tester, 'stock-adjust');

    await enter(tester, 'adjust-quantity', '0');
    await tap(tester, 'adjust-save');
    expect(find.text('Enter a quantity.'), findsOneWidget);
    expect(find.text('Choose a reason.'), findsOneWidget);

    await enter(tester, 'adjust-quantity', '1');
    await choose(tester, find.byKey(const ValueKey('adjust-reason-out')), 'Other');
    await tap(tester, 'adjust-save');
    expect(find.text('Add a note for Other.'), findsOneWidget);
    expect(api.sync.writes.where((w) => w.path.contains('stock')), isEmpty);
  });

  testWidgets('criterion 4: a count records only the differences; a sale synced later still counts', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOil(api, id: 'p2', name: 'ስኳር');
    seedOpening(api, 'p1', 20000);
    seedOpening(api, 'p2', 10000);
    await pumpAs(tester, api: api);
    await syncNow(tester);

    await openStock(tester);
    await tap(tester, 'stock-count');
    // Just synced: no warning.
    expect(find.byKey(const ValueKey('count-anyway')), findsNothing);
    expect(tester.getSize(find.byKey(const ValueKey('count-unit-p1'))).height, greaterThanOrEqualTo(48), reason: 'easy to tap');
    await enter(tester, 'count-quantity-p1', '18');
    await enter(tester, 'count-quantity-p2', '10');
    await tap(tester, 'count-finish');
    expect(find.text('2 counted, 1 differ'), findsOneWidget);
    expect(find.text('−2 bottle less'), findsOneWidget);
    expect(find.text('Same'), findsOneWidget);
    await tap(tester, 'count-record');

    // Another phone's sale, made before the count but synced after it.
    api.sync.moveElsewhere('l1', 'p1', -2000);
    await syncNow(tester);
    final counted = [
      for (final m in api.sync.stockMovements)
        if (m['kind'] == 'count') m,
    ];
    expect(counted.single, containsPair('quantityMilli', -2000));
    expect(api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', 16000));
    await openStock(tester);
    expect(lineShows('p1', '16 bottle'), findsOneWidget);
    expect(lineShows('p2', '10 bottle'), findsOneWidget);
  });

  testWidgets('§4.5: a sale that arrives while the count goes on does not change what was counted', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 20000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    await openStock(tester);
    await tap(tester, 'stock-count');
    // 20 on the shelf, as the phone says.
    await enter(tester, 'count-quantity-p1', '20');

    // Then another phone sells 2, and this phone pulls it before Finish.
    api.sync.moveElsewhere('l1', 'p1', -2000);
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    await container.read(syncServiceProvider).syncNow();
    await tester.pumpAndSettle();

    await tap(tester, 'count-finish');
    expect(find.text('1 counted, 0 differ'), findsOneWidget);
    await tap(tester, 'count-record');
    await syncNow(tester);
    expect(api.sync.stockMovements.where((m) => m['kind'] == 'count'), isEmpty);
    expect(api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', 18000));
  });

  testWidgets('§4.1: a carton typed offline stays 12 bottles when the carton changes before it is sent', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 40000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    api.sync.offline = true;
    await openStock(tester);
    await tap(tester, 'stock-p1');
    await tap(tester, 'stock-adjust');
    await enter(tester, 'adjust-quantity', '1');
    await choose(tester, find.byKey(const ValueKey('adjust-reason-out')), 'Damaged');
    await choose(tester, find.byKey(const ValueKey('adjust-unit')), 'carton (12)');
    await tap(tester, 'adjust-save');

    final units = api.sync.catalog[SyncedEntity.products]!['p1']!['units']! as List<Object?>;
    api.sync.changeCatalogElsewhere(SyncedEntity.products, 'p1', {
      'units': [
        units.first,
        {...units.last! as Map<String, Object?>, 'factorMilli': 24000},
      ],
    });
    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', 28000));
    await openStock(tester);
    expect(lineShows('p1', '28 bottle'), findsOneWidget);
  });

  testWidgets('§3.5: history shows the balance after each movement, and keeps a movement once it is sent', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 5000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    await openStock(tester);
    await tap(tester, 'stock-p1');
    expect(find.text('Left: 5 bottle'), findsOneWidget);

    api.sync.offline = true;
    await tap(tester, 'stock-adjust');
    await enter(tester, 'adjust-quantity', '1');
    await choose(tester, find.byKey(const ValueKey('adjust-reason-out')), 'Damaged');
    await tap(tester, 'adjust-save');
    expect(find.textContaining('Waiting to send'), findsOneWidget);
    expect(find.text('Left: 4 bottle'), findsOneWidget);

    // Sent while the page is open: the movement stays, now from the server.
    api.sync.offline = false;
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    await container.read(syncServiceProvider).syncNow();
    await tester.pumpAndSettle();
    expect(find.textContaining('Waiting to send'), findsNothing);
    expect(find.text('Damaged'), findsOneWidget);
    expect(find.text('Left: 4 bottle'), findsOneWidget);
    expect(find.text('Left: 5 bottle'), findsOneWidget);
  });

  testWidgets('§3.3: a count on a phone that has not synced warns first', (tester) async {
    final api = FakeApi();
    seedOil(api);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    // The last pull was an hour ago, and the phone is offline since.
    api.sync.offline = true;
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    await container
        .read(sharedPreferencesProvider)
        .setString('stock.pulled.${shop.id}', DateTime.now().subtract(const Duration(hours: 1)).toUtc().toIso8601String());
    container.invalidate(stockPulledAtProvider);
    await openStock(tester);
    await tap(tester, 'stock-count');
    expect(find.textContaining('last synced 60 min ago'), findsOneWidget);
    await tap(tester, 'count-anyway');
    expect(find.byKey(const ValueKey('count-finish')), findsOneWidget);
  });

  testWidgets('criterion 5: a second opening stock is refused after sync, and the sync screen says to adjust', (tester) async {
    final api = FakeApi();
    seedOil(api);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    api.sync.offline = true;
    await openStock(tester);
    await tap(tester, 'stock-opening');
    await enter(tester, 'opening-quantity-p1', '4');
    await tap(tester, 'opening-save');

    // Another phone entered it first.
    seedOpening(api, 'p1', 9000);
    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.stockMovements, hasLength(1));
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-sync');
    expect(find.textContaining('This product already has opening stock here. Use Adjust.'), findsOneWidget);
    expect(find.text('Opening stock of ዘይት 1 ሊትር'), findsOneWidget);
  });

  testWidgets('criterion 6: a cashier sees stock but can’t adjust or count; a held movement counts for nothing', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 3000);
    await pumpAs(tester, api: api, access: cashier);
    await syncNow(tester);
    await openStock(tester);
    expect(lineShows('p1', '3 bottle'), findsOneWidget);
    expect(find.byKey(const ValueKey('stock-opening')), findsNothing);
    expect(find.byKey(const ValueKey('stock-count')), findsNothing);
    await tap(tester, 'stock-p1');
    expect(find.byKey(const ValueKey('stock-adjust')), findsNothing);
  });

  testWidgets('criterion 6: a movement the server holds for the owner leaves the balance as it was', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 3000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    api.sync.offline = true;
    await openStock(tester);
    await tap(tester, 'stock-p1');
    await tap(tester, 'stock-adjust');
    await enter(tester, 'adjust-quantity', '1');
    await choose(tester, find.byKey(const ValueKey('adjust-reason-out')), 'Lost or stolen');
    await tap(tester, 'adjust-save');
    expect(find.text('2 bottle'), findsOneWidget);

    // The owner removed this person's permission meanwhile.
    api.sync.quarantineStock = true;
    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.stockMovements, hasLength(1));
    await openStock(tester);
    expect(lineShows('p1', '3 bottle'), findsOneWidget);
  });

  testWidgets('criterion 9: low stock on Home and in the filter; the level is set on the product form', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOil(api, id: 'p2', name: 'ስኳር');
    seedOpening(api, 'p1', 3000);
    seedOpening(api, 'p2', 30000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    expect(find.byKey(const ValueKey('home-stock-low')), findsNothing);

    await tap(tester, 'home-products');
    await tap(tester, 'product-p1');
    await enter(tester, 'product-low-stock', '5');
    await tap(tester, 'product-save');
    await syncNow(tester);
    expect(api.sync.catalog[SyncedEntity.products]!['p1'], containsPair('lowStockMilli', 5000));
    await reveal(tester, 'home-stock-low');
    expect(find.text('1 product low'), findsOneWidget);

    await tap(tester, 'home-stock-low');
    expect(find.byKey(const ValueKey('stock-p1')), findsOneWidget);
    expect(find.byKey(const ValueKey('stock-p2')), findsNothing);
  });

  testWidgets('§3.5: history offline shows the phone’s own movements and says to connect', (tester) async {
    final api = FakeApi();
    seedOil(api);
    seedOpening(api, 'p1', 3000);
    await pumpAs(tester, api: api);
    await syncNow(tester);
    api.sync.offline = true;
    await openStock(tester);
    await tap(tester, 'stock-p1');
    await tap(tester, 'stock-adjust');
    await enter(tester, 'adjust-quantity', '1');
    await tap(tester, 'adjust-direction');
    await tester.tap(find.text('In'));
    await tester.pumpAndSettle();
    await choose(tester, find.byKey(const ValueKey('adjust-reason-in')), 'Found');
    await tap(tester, 'adjust-save');
    await goBack(tester);
    await tap(tester, 'stock-p1');
    expect(find.text('Connect to see the full history.'), findsOneWidget);
    expect(find.textContaining('Waiting to send'), findsOneWidget);
    expect(find.text('4 bottle'), findsWidgets);
  });

  for (final language in ['am', 'om']) {
    testWidgets('criterion 11 [$language]: the Stock screens in the person’s language', (tester) async {
      final l10n = l10nFor(language);
      final api = FakeApi();
      seedOil(api);
      await pumpAs(tester, api: api, language: language);
      await syncNow(tester);
      await openStock(tester);
      expect(find.text(l10n.stockTitle), findsOneWidget);
      expect(find.text(l10n.stockOpeningAction), findsOneWidget);
      await tap(tester, 'stock-opening');
      expect(find.text(l10n.stockOpeningTitle), findsOneWidget);
    });
  }
}
