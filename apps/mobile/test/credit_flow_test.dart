import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'customers_flow_test.dart' show SharedText, customersApi, openCustomer;
import 'sales_helpers.dart';
import 'test_app.dart';

// Slice 6 on the phone: selling and returning on credit
// (docs/slices/06-customers-credit.md §3.1, §3.4, §4.3, §9).

/// Home → Sell → [taps] on oil at 95.00 → Pay.
Future<void> toPay(WidgetTester tester, {int taps = 2}) async {
  await backHome(tester);
  await tap(tester, 'home-sell');
  for (var i = 0; i < taps; i++) {
    await tap(tester, 'sell-oil');
  }
  await tap(tester, 'sell-pay');
}

Future<void> choose(WidgetTester tester, String customerId) async {
  await tap(tester, 'pay-customer');
  await tap(tester, 'customer-$customerId');
}

BusinessAccess seller(Set<String> more) => BusinessAccess(
  membershipId: 'm3',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {'sales.create', 'stock.view', ...more},
  },
  deviceCode: 'D03',
);

void main() {
  testWidgets('criterion 1: offline, a new customer pays part and owes the rest', (tester) async {
    final sharer = SharedText();
    final api = await pumpShop(tester, api: customersApi(), sharer: sharer);
    api.sync.offline = true;
    await toPay(tester);
    expect(find.text('Walk-in'), findsOneWidget);
    await tap(tester, 'pay-customer');
    await enter(tester, 'customers-search', 'Meron');
    await tap(tester, 'pick-add');
    await tap(tester, 'customer-save');
    expect(find.text('Meron'), findsOneWidget);
    expect(find.text('Complete'), findsOneWidget, reason: 'paid in full until the amount is less');
    await enter(tester, 'pay-amount-0', '100');
    expect(find.text('Complete, 90.00 Birr on credit'), findsOneWidget);
    expect(textOf(tester, 'pay-after'), 'After this: Owes 90.00 Birr');
    await tap(tester, 'pay-complete');
    expect(find.text('Customer: Meron'), findsOneWidget);
    expect(find.text('On credit'), findsOneWidget);
    await tap(tester, 'receipt-share');
    await tap(tester, 'share-text');
    expect(sharer.texts.single, contains('Total: 190.00 Birr\n\nCash: 100.00\nOn credit: 90.00\n\n'));
    await tap(tester, 'receipt-new-sale');
    await backHome(tester);
    await tap(tester, 'home-sales');
    expect(find.textContaining('Meron · 90.00 Birr on credit'), findsOneWidget);
    await goBack(tester);
    await tap(tester, 'home-customers');
    expect(find.text('Meron'), findsOneWidget);
    expect(find.text('Owes 90.00 Birr'), findsOneWidget);

    api.sync.offline = false;
    await syncNow(tester);
    final sale = api.sync.sales.values.single;
    expect((sale['customerName'], sale['creditSantim']), ('Meron', 9000));
    expect(api.sync.customerBalances[sale['customerId']]!['balanceSantim'], 9000);
  });

  testWidgets('all of it on credit takes no typing', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    await toPay(tester);
    await choose(tester, 'c1');
    expect(find.text('Owes 500.00 Birr'), findsOneWidget);
    await tap(tester, 'pay-all-credit');
    expect(find.text('Complete, 190.00 Birr on credit'), findsOneWidget);
    await tap(tester, 'pay-add');
    expect(find.text('Complete'), findsOneWidget, reason: 'a payment takes what is left');
    await tap(tester, 'pay-remove-0');
    await tap(tester, 'pay-complete');
    final sale = api.sync.sales.values.single;
    expect(sale['payments'], isEmpty);
    expect(sale['creditSantim'], 19000);
    expect(api.sync.customerBalances['c1']!['balanceSantim'], 69000);
  });

  testWidgets('without a customer it must be paid, and the customer stays with the cart', (tester) async {
    await pumpShop(tester, api: customersApi());
    await toPay(tester);
    await tap(tester, 'pay-add');
    await enter(tester, 'pay-amount-0', '50');
    await enter(tester, 'pay-amount-1', '100');
    expect(textOf(tester, 'pay-left'), 'Choose a customer to leave 40.00 Birr unpaid.');
    expect(enabled(tester, 'pay-complete'), isFalse);
    await choose(tester, 'c3');
    expect(find.text('Complete, 40.00 Birr on credit'), findsOneWidget);
    await tap(tester, 'pay-customer-remove');
    expect(enabled(tester, 'pay-complete'), isFalse);
    await choose(tester, 'c3');
    await goBack(tester);
    await tap(tester, 'sell-pay');
    expect(find.text('Hassan'), findsOneWidget);
    // Alone and unpaid again, the one payment is the whole total.
    await tap(tester, 'pay-all-credit');
    await tap(tester, 'pay-customer-remove');
    expect(find.text('Complete'), findsOneWidget);
    expect(enabled(tester, 'pay-complete'), isTrue);
  });

  testWidgets('criterion 2: someone who can’t sell on credit is told so, but may name the customer', (tester) async {
    final api = await pumpShop(tester, api: customersApi(), access: seller({'payments.customer_collect'}));
    await toPay(tester);
    await choose(tester, 'c1');
    expect(find.byKey(const ValueKey('pay-all-credit')), findsNothing);
    await tap(tester, 'pay-add');
    await enter(tester, 'pay-amount-0', '50');
    await enter(tester, 'pay-amount-1', '100');
    expect(textOf(tester, 'pay-left'), '40.00 Birr is still to be paid. You can’t sell on credit.');
    expect(enabled(tester, 'pay-complete'), isFalse);
    await tap(tester, 'pay-remove-1');
    await tap(tester, 'pay-complete');
    final sale = api.sync.sales.values.single;
    expect((sale['customerId'], sale['creditSantim']), ('c1', 0));
    expect(api.sync.customerBalances['c1']!['balanceSantim'], 50000);
  });

  testWidgets('someone who may not see customers sells as before', (tester) async {
    final api = await pumpShop(tester, api: customersApi(), access: cashier);
    await toPay(tester);
    expect(find.byKey(const ValueKey('pay-customer')), findsNothing);
    await tap(tester, 'pay-complete');
    expect(api.sync.sales.values.single['customerId'], isNull);
    expect((api.sync.writes.last.body! as Map).containsKey('customerId'), isFalse);
  });

  group('over the credit limit (§4.3)', () {
    FakeApi limited() {
      final api = customersApi();
      api.sync.catalog[SyncedEntity.customers]!['c1']!['creditLimitSantim'] = 60000;
      return api;
    }

    testWidgets('a person without customers.manage can’t', (tester) async {
      await pumpShop(tester, api: limited(), access: seller({'sales.credit'}));
      await toPay(tester);
      await choose(tester, 'c1');
      await enter(tester, 'pay-amount-0', '90');
      expect(enabled(tester, 'pay-complete'), isTrue, reason: 'exactly at the limit');
      await enter(tester, 'pay-amount-0', '89.99');
      expect(textOf(tester, 'pay-left'), 'Abebe may owe up to 600.00 Birr and owes 500.00 Birr. Ask a manager.');
      expect(enabled(tester, 'pay-complete'), isFalse);
    });

    testWidgets('a manager can, after a warning', (tester) async {
      final api = await pumpShop(tester, api: limited());
      await toPay(tester);
      await choose(tester, 'c1');
      await tap(tester, 'pay-all-credit');
      await tap(tester, 'pay-complete');
      expect(find.text('Abebe may owe up to 600.00 Birr and owes 500.00 Birr.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.sync.sales, isEmpty);
      await tap(tester, 'pay-complete');
      await tap(tester, 'pay-over-limit-ok');
      expect(api.sync.customerBalances['c1']!['balanceSantim'], 69000);
    });
  });

  testWidgets('a return comes off the debt first, and the rest is money', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    await toPay(tester);
    await choose(tester, 'c3');
    await enter(tester, 'pay-amount-0', '130');
    await tap(tester, 'pay-complete');
    await tap(tester, 'receipt-new-sale');
    await backHome(tester);
    await openCustomer(tester, 'c3');
    expect(textOf(tester, 'customer-owed'), 'Owes 60.00 Birr');
    await tester.tap(find.text('Sale ME-D01-000001'));
    await tester.pumpAndSettle();
    await tap(tester, 'sale-return');
    expect(textOf(tester, 'return-owed'), 'Owes 60.00 Birr');
    await tap(tester, 'return-all');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('return-off-debt'))).controller!.text, '60.00');
    expect(textOf(tester, 'return-total'), '130.00 Birr');
    await enter(tester, 'return-off-debt', '200');
    expect(find.text('At most 190.00 Birr.'), findsOneWidget);
    await enter(tester, 'return-off-debt', '50');
    expect(textOf(tester, 'return-total'), '140.00 Birr');
    await enter(tester, 'return-reason', 'Broken');
    await tap(tester, 'return-save');
    expect(find.text('Taken off the debt: 50.00'), findsOneWidget);
    final back = (api.sync.sales.values.single['returns']! as List).single as Map;
    expect((back['creditSantim'], (back['payments'] as List).single['amountSantim']), (5000, 14000));
    await goBack(tester);
    expect(textOf(tester, 'customer-owed'), 'Owes 10.00 Birr');
    expect(find.text('Return ME-D01-000002'), findsOneWidget);
  });

  testWidgets('returned by someone who may not see customers, the sale’s own credit comes off', (tester) async {
    final api = customersApi();
    api.sync.sellElsewhere('s1', 'oil', 2000, at: DateTime(2026, 12, 23), actorId: 'u1', customerId: 'c1', creditSantim: 9000);
    await pumpShop(tester, api: api, access: seller({'sales.return'}));
    await tap(tester, 'home-sales');
    await tap(tester, 'sale-s1');
    await tap(tester, 'sale-return');
    expect(find.byKey(const ValueKey('return-owed')), findsNothing, reason: 'what they owe isn’t for this person');
    await tap(tester, 'return-all');
    expect(textOf(tester, 'return-total'), '100.00 Birr');
    await enter(tester, 'return-reason', 'Broken');
    await tap(tester, 'return-save');
    expect(api.sync.customerBalances['c1']!['balanceSantim'], 50000);
  });

  for (final language in ['am', 'om']) {
    testWidgets('$language: large text fits on a small phone', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final l10n = await AppLocalizations.delegate.load(Locale(language));
      final api = customersApi();
      api.sync.seedCustomer('c0', 'ሀ ወይዘሮ አልማዝ ገብረሥላሴ ወልደማርያም', phone: '+251911000000', owedSantim: 1234567890, creditLimitSantim: 100);
      await pumpShop(tester, api: api, language: language);
      await toPay(tester);
      await tap(tester, 'pay-customer');
      await enter(tester, 'customers-search', '0911000000');
      await tap(tester, 'customer-c0');
      await enter(tester, 'pay-amount-0', '50');
      await tap(tester, 'pay-complete');
      await tap(tester, 'pay-over-limit-ok');
      expect(find.text(l10n.payOnCredit), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
