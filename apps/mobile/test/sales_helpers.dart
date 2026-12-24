import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/catalog/price_id.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/features/sales/receipt_screen.dart';

import 'test_app.dart';

// A shop with prices and stock, for the tests of selling and of past sales.

const units = [('bottle', 1000), ('carton', 12000)];

void seedProduct(FakeApi api, String id, String name, {bool taxExempt = false}) => api.sync.catalog[SyncedEntity.products]![id] = {
  'id': id,
  'name': name,
  'categoryId': null,
  'code': null,
  'taxExempt': taxExempt,
  'archived': false,
  'lowStockMilli': null,
  'version': 1,
  'units': [
    for (final (i, (key, factor)) in units.indexed)
      {'id': '$id-$key', 'key': key, 'name': null, 'factorMilli': factor, 'isBase': i == 0, 'sort': i, 'archived': false},
  ],
};

void seedPrice(FakeApi api, String unitId, int? santim, {String level = 'pl-retail', int version = 1}) {
  final id = priceId(unitId, level, null);
  api.sync.catalog[SyncedEntity.prices]![id] = {
    'id': id,
    'productUnitId': unitId,
    'priceLevelId': level,
    'locationId': null,
    'priceSantim': santim,
    'version': version,
  };
}

/// Oil at 95.00 a bottle and 1,080.00 a carton, 100 bottles in stock; sugar without a price or stock.
FakeApi shopApi() {
  final api = FakeApi();
  seedProduct(api, 'oil', 'ዘይት 1 ሊትር');
  seedProduct(api, 'sugar', 'ስኳር');
  seedPrice(api, 'oil-bottle', 9500);
  seedPrice(api, 'oil-carton', 108000);
  api.sync.moveElsewhere('l1', 'oil', 100000);
  return api;
}

const cashier = BusinessAccess(
  membershipId: 'm3',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {'sales.create', 'stock.view'},
  },
  deviceCode: 'D03',
);

Future<FakeApi> pumpShop(WidgetTester tester, {FakeApi? api, String language = 'en', BusinessAccess? access, AppDatabase? db, ReceiptSharer? sharer}) async {
  final fake = api ?? shopApi();
  if (access != null) fake.accessResult = access;
  await pumpApp(tester, setUpPrefs(language), session: signedIn, pins: {'u1': '1111'}, unlocked: 'u1', api: fake, db: db, overrides: [
    if (sharer != null) receiptSharerProvider.overrideWithValue(sharer),
  ]);
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
  return fake;
}

ProviderContainer containerOf(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).first);
  await tester.pumpAndSettle();
}

Future<void> backHome(WidgetTester tester) async {
  while (find.byKey(const ValueKey('home-business-name')).evaluate().isEmpty) {
    await goBack(tester);
  }
}

Future<void> syncNow(WidgetTester tester) async {
  await backHome(tester);
  await tester.tap(find.byIcon(Icons.settings));
  await tester.pumpAndSettle();
  await tap(tester, 'settings-sync');
  await tap(tester, 'sync-now');
  await backHome(tester);
}

String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

bool enabled(WidgetTester tester, String key) => tester
    .widget<ButtonStyleButton>(
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.bySubtype<ButtonStyleButton>(), matchRoot: true),
    )
    .enabled;

/// Home → Sell → [taps] on oil → Pay → Complete, and back Home.
Future<void> sellOil(WidgetTester tester, {int taps = 1}) async {
  await backHome(tester);
  await tap(tester, 'home-sell');
  for (var i = 0; i < taps; i++) {
    await tap(tester, 'sell-oil');
  }
  await tap(tester, 'sell-pay');
  await tap(tester, 'pay-complete');
  await tap(tester, 'receipt-new-sale');
  await backHome(tester);
}
