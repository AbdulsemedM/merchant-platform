import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/app/session/session_providers.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/catalog/price_id.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/features/sales/receipt_screen.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'test_app.dart';

// Slice 5 (sales) on the phone: selling, the cart, payment and the receipt
// (docs/slices/05-sales.md §3, §10).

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

class FakeSharer extends ReceiptSharer {
  final List<(Uint8List, String)> images = [];
  final List<String> texts = [];

  @override
  Future<void> image(Uint8List png, String name) async => images.add((png, name));

  @override
  Future<void> text(String text) async => texts.add(text);
}

void main() {
  testWidgets('criterion 1: one item for the exact cash, offline, in four taps; stock lower at once, sent once', (tester) async {
    final api = await pumpShop(tester, access: cashier);
    api.sync.offline = true;

    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    expect(textOf(tester, 'cart-total'), '95.00 Birr');
    await tap(tester, 'sell-pay');
    expect(textOf(tester, 'pay-due'), '95.00 Birr');
    await tap(tester, 'pay-complete');

    expect(find.text('Sale recorded'), findsOneWidget);
    expect(find.text('ME-D03-000001'), findsOneWidget);
    expect(find.byKey(const ValueKey('receipt-change')), findsNothing);

    // New sale: the list again, the cart empty, the stock lower.
    await tap(tester, 'receipt-new-sale');
    expect(find.byKey(const ValueKey('cart-bar')), findsNothing);
    expect(find.descendant(of: find.byKey(const ValueKey('sell-oil')), matching: find.text('99 bottle')), findsOneWidget);
    await backHome(tester);
    expect(textOf(tester, 'sold-today'), '95.00 Birr');

    api.sync.offline = false;
    await syncNow(tester);
    await syncNow(tester);
    expect(api.sync.sales, hasLength(1));
    expect([for (final w in api.sync.writes) w.path], ['/businesses/b1/sales']);
    expect(api.sync.stockBalances['l1/oil'], containsPair('quantityMilli', 99000));
  });

  testWidgets('a cart of units with a discount and two payments; the change is shown and on the receipt', (tester) async {
    final api = await pumpShop(tester);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'sell-oil');
    await tap(tester, 'sell-unit-oil-carton');
    expect(textOf(tester, 'sell-in-cart-oil'), '2 bottle + 1 carton in the cart');
    expect(textOf(tester, 'cart-total'), '1,270.00 Birr');

    await tap(tester, 'cart-bar');
    await tap(tester, 'cart-more-oil-bottle');
    expect(textOf(tester, 'cart-amount-oil-bottle'), '285.00');
    await tap(tester, 'cart-quantity-oil-carton');
    await enter(tester, 'sale-quantity', '0.5');
    await tap(tester, 'sale-quantity-save');
    expect(textOf(tester, 'cart-screen-total'), '825.00 Birr');
    await tap(tester, 'cart-discount');
    await tap(tester, 'discount-percent');
    await enter(tester, 'discount-input', '10');
    expect(find.text('82.50 Birr'), findsOneWidget);
    await enter(tester, 'discount-reason', 'Regular');
    await tap(tester, 'discount-save');
    expect(textOf(tester, 'cart-screen-total'), '742.50 Birr');

    await tap(tester, 'cart-pay');
    await tap(tester, 'pay-0-telebirr');
    await tap(tester, 'pay-add');
    // The first waits for its amount; the second, in cash, takes the rest.
    expect(enabled(tester, 'pay-complete'), isFalse);
    await enter(tester, 'pay-amount-0', '500');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('pay-amount-1'))).controller!.text, '242.50');
    expect(enabled(tester, 'pay-complete'), isTrue);
    await enter(tester, 'pay-reference-0', 'TX99');
    await enter(tester, 'pay-given-1', '200');
    expect(find.text('Still due: 42.50 Birr'), findsOneWidget);
    expect(enabled(tester, 'pay-complete'), isFalse);
    await enter(tester, 'pay-given-1', '300');
    expect(textOf(tester, 'pay-change'), '57.50 Birr');
    await tap(tester, 'pay-complete');

    expect(textOf(tester, 'receipt-change'), '57.50 Birr');
    expect(find.text('telebirr · TX99'), findsOneWidget);
    await syncNow(tester);
    final sale = api.sync.sales.values.single;
    expect(sale, containsPair('totalSantim', 74250));
    expect(sale, containsPair('discountSantim', 8250));
    expect(sale, containsPair('discountReason', 'Regular'));
    expect([for (final p in sale['payments']! as List) (p as Map)['amountSantim']], [50000, 24250]);
  });

  testWidgets('payments that miss or pass the total say so, and can’t be completed', (tester) async {
    await pumpShop(tester);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'sell-pay');
    await tap(tester, 'pay-add');
    await enter(tester, 'pay-amount-0', '50');
    await enter(tester, 'pay-amount-1', '40');
    expect(textOf(tester, 'pay-left'), 'Still due: 5.00 Birr');
    expect(enabled(tester, 'pay-complete'), isFalse);
    await enter(tester, 'pay-amount-1', '50');
    expect(textOf(tester, 'pay-left'), '5.00 Birr too much');
    expect(enabled(tester, 'pay-complete'), isFalse);
    await tap(tester, 'pay-remove-1');
    expect(find.byKey(const ValueKey('pay-left')), findsNothing);
    expect(enabled(tester, 'pay-complete'), isTrue);
  });

  testWidgets('no price: it’s asked once, then used again; selling more than there is only warns', (tester) async {
    await pumpShop(tester, access: cashier);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-sugar');
    await enter(tester, 'sale-price', 'x');
    await tap(tester, 'sale-price-save');
    expect(find.text('Enter an amount, with up to 2 decimals.'), findsOneWidget);
    await enter(tester, 'sale-price', '80');
    await tap(tester, 'sale-price-save');
    await tap(tester, 'sell-sugar');
    expect(find.byKey(const ValueKey('sale-price')), findsNothing);
    expect(textOf(tester, 'cart-total'), '160.00 Birr');
    await tap(tester, 'cart-bar');
    expect(textOf(tester, 'cart-short-sugar-bottle'), 'None left here');
    expect(enabled(tester, 'cart-pay'), isTrue);
  });

  testWidgets('criterion 7: without sales.discount, no price change and no discount', (tester) async {
    await pumpShop(tester, access: cashier);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'cart-bar');
    expect(find.byKey(const ValueKey('cart-discount')), findsNothing);
    expect(enabled(tester, 'cart-price-oil-bottle'), isFalse);
  });

  testWidgets('a discount given before the permission was removed has to be taken out', (tester) async {
    final db = memoryDatabase();
    final api = await pumpShop(tester, db: db);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'cart-bar');
    await tap(tester, 'cart-price-oil-bottle');
    await enter(tester, 'sale-price', '90');
    await tap(tester, 'sale-price-save');
    await tap(tester, 'cart-discount');
    await enter(tester, 'discount-input', '5');
    await tap(tester, 'discount-save');
    expect(textOf(tester, 'cart-screen-total'), '85.00 Birr');

    api.accessResult = cashier;
    containerOf(tester).invalidate(accessProvider);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cart-problem')), findsOneWidget);
    expect(enabled(tester, 'cart-pay'), isFalse);
    await tap(tester, 'cart-discount');
    await tap(tester, 'cart-price-oil-bottle');
    expect(find.byKey(const ValueKey('sale-price')), findsNothing);
    await tap(tester, 'sale-price-set');
    expect(textOf(tester, 'cart-screen-total'), '95.00 Birr');
    expect(enabled(tester, 'cart-pay'), isTrue);
  });

  testWidgets('a price that changed meanwhile is said before paying, and can be kept', (tester) async {
    final api = await pumpShop(tester);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    seedPrice(api, 'oil-bottle', 9900, version: 2);
    await syncNow(tester);

    await tap(tester, 'home-sell');
    expect(textOf(tester, 'cart-total'), '99.00 Birr');
    // Pay goes through the cart, where it says so.
    await tap(tester, 'sell-pay');
    expect(textOf(tester, 'cart-price-changed-oil-bottle'), 'The price of ዘይት 1 ሊትር is now 99.00 (was 95.00)');
    await tap(tester, 'cart-price-keep-oil-bottle');
    expect(find.byKey(const ValueKey('cart-price-changed-oil-bottle')), findsNothing);
    expect(textOf(tester, 'cart-screen-total'), '95.00 Birr');
    await tap(tester, 'cart-pay');
    expect(textOf(tester, 'pay-due'), '95.00 Birr');
  });

  testWidgets('another price level prices the cart again, without calling it a change, and is remembered', (tester) async {
    final api = shopApi();
    seedPrice(api, 'oil-bottle', 9000, level: 'pl-wholesale');
    await pumpShop(tester, api: api);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'sell-level');
    await tap(tester, 'sell-level-pl-wholesale');
    expect(textOf(tester, 'cart-total'), '90.00 Birr');
    await tap(tester, 'sell-pay');
    await tap(tester, 'pay-complete');
    await tap(tester, 'receipt-new-sale');
    expect(find.text('Wholesale'), findsOneWidget);
    await syncNow(tester);
    expect(api.sync.sales.values.single, containsPair('priceLevelId', 'pl-wholesale'));
  });

  testWidgets('criterion 11: the cart survives locking and closing the app', (tester) async {
    final db = memoryDatabase();
    final api = await pumpShop(tester, db: db);
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'sell-pay');
    containerOf(tester).read(accountsProvider.notifier).lock();
    await tester.pumpAndSettle();
    await tap(tester, 'lock-user-u1');
    await tester.runAsync(() async {});
    containerOf(tester).read(accountsProvider.notifier).unlock('u1');
    await tester.pumpAndSettle();
    await tap(tester, 'home-sell');
    expect(textOf(tester, 'cart-total'), '95.00 Birr');

    // Closed and opened again.
    await tester.pumpWidget(const SizedBox());
    await pumpShop(tester, api: api, db: db);
    await tap(tester, 'home-sell');
    expect(textOf(tester, 'cart-total'), '95.00 Birr');
  });

  testWidgets('selling doesn’t wait for a server that is slow to say what the person may do', (tester) async {
    final db = memoryDatabase();
    await IdentityCache(db).saveAccess('u1', shop, cashier);
    final sync = shopApi();
    await pumpShop(tester, api: sync, db: db);
    // Opened again, with the answer still on its way.
    await tester.pumpWidget(const SizedBox());
    sync.accessGate = Completer();
    await pumpShop(tester, api: sync, db: db);
    await tap(tester, 'home-sell');
    expect(find.byKey(const ValueKey('sell-oil')), findsOneWidget);
  });

  testWidgets('nowhere to sell: says to ask the owner', (tester) async {
    await pumpShop(
      tester,
      access: const BusinessAccess(
        membershipId: 'm4',
        businessWideRole: null,
        permissionsByLocation: {
          'l1': {'stock.view'},
        },
        deviceCode: 'D04',
      ),
    );
    await tap(tester, 'home-sell');
    expect(find.text('You can’t sell at any location. Ask the owner.'), findsOneWidget);
  });

  for (final language in ['en', 'am', 'om']) {
    testWidgets('criterion 13 [$language]: the receipt shares as an image and as text', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      final api = shopApi();
      api.sync.business = {'pricesPerLocation': false, 'tax': {'name': 'VAT', 'rateBp': 1500, 'included': true}};
      final sharer = FakeSharer();
      await pumpShop(tester, api: api, language: language, sharer: sharer);
      await tap(tester, 'home-sell');
      await tap(tester, 'sell-oil');
      await tap(tester, 'sell-pay');
      await enter(tester, 'pay-given-0', '100');
      await tap(tester, 'pay-complete');

      await tap(tester, 'receipt-share');
      await tap(tester, 'share-text');
      final text = sharer.texts.single;
      for (final part in [
        'Almaz Trading',
        'Merkato shop',
        'ME-D01-000001',
        'ዘይት 1 ሊትር',
        '1 ${l10n.unitBottle} × 95.00 = 95.00',
        '${l10n.priceTaxIncluded('VAT 15%')}: 12.39',
        '${l10n.saleTotal}: ${l10n.moneyAmount('95.00')}',
        '${l10n.payChange}: 5.00',
        l10n.receiptNotFiscal,
      ]) {
        expect(text, contains(part));
        // The picture says the same.
        final shown = part.split(RegExp(' = |: ')).last;
        expect(find.textContaining(shown, findRichText: true), findsWidgets);
      }

      await tap(tester, 'receipt-share');
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('share-image')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        for (var i = 0; i < 50 && sharer.images.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      final (png, name) = sharer.images.single;
      expect(name, 'ME-D01-000001');
      expect(png.sublist(1, 4), 'PNG'.codeUnits);
    });
  }
}
