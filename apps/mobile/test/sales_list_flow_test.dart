import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/sales/sales.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'sales_helpers.dart';
import 'test_app.dart';

// Slice 5 (sales) on the phone: the list of sales, a sale's page and returns
// (docs/slices/05-sales.md §3.5, §4.6, §10).

Finder saleNumbered(String number) => find.ancestor(of: find.text(number), matching: find.byType(ListTile));

Future<void> openSale(WidgetTester tester, String number) async {
  await tester.tap(find.text(number));
  await tester.pumpAndSettle();
}

/// The key of a return field for the first line of the only sale made here.
String lineKey(WidgetTester tester, String prefix) =>
    (tester.widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(prefix))).first.key!
            as ValueKey<String>)
        .value;

void main() {
  SaleSummary summary(String id, int minute, {SaleStatus status = SaleStatus.recorded, int returned = 0}) => SaleSummary(
    id: id,
    locationId: 'l1',
    number: id,
    totalSantim: 100,
    returnedSantim: returned,
    actorUserId: 'u1',
    occurredAt: DateTime.utc(2026, 12, 24, 9, minute),
    status: status,
  );

  test('this phone’s sales and the server’s make one list, without gaps or doubles', () {
    List<String> ids(List<SaleSummary> l) => [for (final s in l) s.id];
    final server = [summary('c', 30), summary('b', 20)];
    final here = [
      summary('d', 40, status: SaleStatus.pending),
      summary('b', 20, status: SaleStatus.quarantined, returned: 50),
      summary('a', 10),
      summary('z', 5, status: SaleStatus.pending),
    ];
    final all = mergeSales(here, server, more: false);
    expect(ids(all), ['d', 'c', 'b', 'a', 'z']);
    // The owner accepted it since, and a return made here isn't on the server yet.
    expect((all[2].status, all[2].returnedSantim), (SaleStatus.recorded, 50));
    // "a" comes with its page; an unsent sale is never left out.
    expect(ids(mergeSales(here, server, more: true)), ['d', 'c', 'b', 'z']);
    expect(ids(mergeSales(here, const [], more: false)), ['d', 'b', 'a', 'z']);
  });

  testWidgets('sales made here show at once; the others’ when connected; found by number', (tester) async {
    final api = await pumpShop(tester);
    api.sync.sellElsewhere('far', 'oil', 2000, at: DateTime.now().subtract(const Duration(hours: 1)));
    api.sync.offline = true;
    await sellOil(tester);
    await tap(tester, 'home-sales');
    expect(find.descendant(of: saleNumbered('ME-D01-000001'), matching: find.textContaining('Waiting to send')), findsOneWidget);
    expect(find.text('ME-D07-000001'), findsNothing);
    expect(find.text('These are this phone’s sales. Connect to see the others.'), findsOneWidget);

    api.sync.offline = false;
    await syncNow(tester);
    await tap(tester, 'home-sales');
    expect(find.textContaining('Waiting to send'), findsNothing);
    expect(saleNumbered('ME-D01-000001'), findsOneWidget);
    expect(find.descendant(of: saleNumbered('ME-D07-000001'), matching: find.textContaining('Dawit')), findsOneWidget);

    await enter(tester, 'sales-search', 'd07');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('ME-D01-000001'), findsNothing);
    expect(saleNumbered('ME-D07-000001'), findsOneWidget);
    // Not part of any number: nothing found, and the server isn't asked.
    final calls = api.calls.length;
    await enter(tester, 'sales-search', 'ዘይት');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('No sales here.'), findsOneWidget);
    expect(api.calls, hasLength(calls));
  });

  testWidgets('older pages, and one day at a time', (tester) async {
    final api = shopApi()..salesPageSize = 2;
    final now = DateTime.now();
    for (var i = 0; i < 5; i++) {
      api.sync.sellElsewhere('s$i', 'oil', 1000, at: DateTime(now.year, now.month, now.day - i, 0, 1), number: 'ME-D07-00000$i');
    }
    await pumpShop(tester, api: api);
    await tap(tester, 'home-sales');
    expect(find.textContaining('ME-D07-'), findsNWidgets(2));
    await tap(tester, 'sales-more');
    await tap(tester, 'sales-more');
    expect(find.byKey(const ValueKey('sales-more')), findsNothing);
    await reveal(tester, 'sale-s4');
    expect(find.text('ME-D07-000004'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sales-choose-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sales-day-3')));
    await tester.pumpAndSettle();
    expect(find.textContaining('ME-D07-'), findsOneWidget);
    expect(find.text('ME-D07-000003'), findsOneWidget);
  });

  testWidgets('criterion 10: a cashier sees only their own sales', (tester) async {
    final api = shopApi();
    api.sync.sellElsewhere('far', 'oil', 1000, at: DateTime.now());
    await pumpShop(tester, api: api, access: cashier);
    await sellOil(tester);
    await syncNow(tester);
    await tap(tester, 'home-sales');
    expect(saleNumbered('ME-D03-000001'), findsOneWidget);
    expect(find.text('ME-D07-000001'), findsNothing);
    await openSale(tester, 'ME-D03-000001');
    expect(find.byKey(const ValueKey('sale-share')), findsOneWidget);
    expect(find.byKey(const ValueKey('sale-return')), findsNothing, reason: 'returns need sales.return');
  });

  testWidgets('a sale made on another phone has to be opened online first', (tester) async {
    final api = shopApi();
    api.sync.sellElsewhere('far', 'oil', 3000, at: DateTime.now());
    await pumpShop(tester, api: api);
    await tap(tester, 'home-sales');
    api.sync.offline = true;
    await openSale(tester, 'ME-D07-000001');
    expect(find.text('Connect to find this sale.'), findsOneWidget);
    api.sync.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('3 bottle × 95.00'), findsOneWidget);

    // Then goods can be given back here, also offline.
    api.sync.offline = true;
    await tap(tester, 'sale-return');
    await tap(tester, 'return-more-far-line');
    await enter(tester, 'return-reason', 'Leaking');
    await tap(tester, 'return-save');
    expect(find.text('ME-D01-000001'), findsOneWidget);
    expect(find.text('Waiting to send'), findsOneWidget);
    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.sales['far']!['returns'], hasLength(1));
  });

  testWidgets('criterion 9: given back in parts, exactly what was paid; broken goods stay out of stock', (tester) async {
    final api = await pumpShop(tester);
    await sellOil(tester, taps: 3);
    await syncNow(tester);
    await tap(tester, 'home-sales');
    await openSale(tester, 'ME-D01-000001');
    await tap(tester, 'sale-return');

    // Nothing chosen, no reason.
    await tap(tester, 'return-save');
    expect(find.text('Choose what is returned.'), findsOneWidget);
    expect(find.text('Say why it was returned.'), findsOneWidget);
    // More than was sold.
    final quantity = lineKey(tester, 'return-quantity-');
    await enter(tester, quantity, '4');
    expect(find.text('Only 3 bottle of this line can still be returned.'), findsOneWidget);
    expect(textOf(tester, 'return-total'), '0.00 Birr');

    await enter(tester, quantity, '1');
    await tap(tester, lineKey(tester, 'return-restock-'));
    expect(textOf(tester, 'return-total'), '95.00 Birr');
    await enter(tester, 'return-reason', 'Broken');
    await tap(tester, 'return-save');
    expect(find.text('ዘይት 1 ሊትር: 1 bottle, not put back in stock'), findsOneWidget);

    // The rest.
    await tap(tester, 'sale-return');
    expect(find.text('2 bottle can be returned'), findsOneWidget);
    await tap(tester, 'return-all');
    expect(textOf(tester, 'return-total'), '190.00 Birr');
    await tap(tester, 'return-pay-telebirr');
    await enter(tester, 'return-reference', 'TX5');
    await enter(tester, 'return-reason', 'Wrong product');
    await tap(tester, 'return-save');
    expect(find.byKey(const ValueKey('sale-return')), findsNothing, reason: 'nothing is left');

    await syncNow(tester);
    final returns = (api.sync.sales.values.single['returns']! as List).cast<Map<String, Object?>>();
    expect([for (final r in returns) r['totalSantim']], [9500, 19000]);
    expect([for (final r in returns) r['number']], ['ME-D01-000002', 'ME-D01-000003']);
    expect((returns.last['payments']! as List).single, containsPair('reference', 'TX5'));
    expect(api.sync.stockBalances['l1/oil'], containsPair('quantityMilli', 99000));
    await reveal(tester, 'sold-today');
    expect(textOf(tester, 'sold-today'), '0.00 Birr');
    await tap(tester, 'home-sales');
    expect(find.textContaining('285.00 Birr given back'), findsOneWidget);
  });

  testWidgets('a sale the owner has to review says so', (tester) async {
    final api = await pumpShop(tester);
    api.sync.quarantineSales = true;
    await sellOil(tester);
    await syncNow(tester);
    await tap(tester, 'home-sales');
    expect(find.textContaining('Waiting for the owner'), findsOneWidget);
    await openSale(tester, 'ME-D01-000001');
    expect(textOf(tester, 'sale-status'), 'Waiting for the owner');
  });

  for (final language in ['am', 'om']) {
    testWidgets('the sales screens in the person’s language [$language]', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      await pumpShop(tester, language: language);
      await sellOil(tester);
      await tap(tester, 'home-sales');
      expect(find.text(l10n.homeSales), findsOneWidget);
      await openSale(tester, 'ME-D01-000001');
      await tap(tester, 'sale-return');
      await tap(tester, 'return-all');
      expect(find.text(l10n.returnRestock), findsOneWidget);
      await enter(tester, 'return-reason', 'x');
      await tap(tester, 'return-save');
      expect(find.text(l10n.returnsTitle), findsOneWidget);
    });
  }
}
