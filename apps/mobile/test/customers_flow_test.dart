import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/features/sales/receipt_screen.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'sales_helpers.dart';
import 'test_app.dart';

// Slice 6 on the phone: customers and money received
// (docs/slices/06-customers-credit.md §3.2, §3.3, §3.5, §5).

FakeApi customersApi() {
  final api = shopApi();
  api.sync
    ..seedCustomer('c1', 'Abebe', phone: '+251911223344', owedSantim: 50000)
    ..seedCustomer('c2', 'Chaltu', owedSantim: 120000)
    ..seedCustomer('c3', 'Hassan');
  return api;
}

const collector = BusinessAccess(
  membershipId: 'm3',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {'sales.create', 'stock.view', 'payments.customer_collect'},
  },
  deviceCode: 'D03',
);

class SharedText extends ReceiptSharer {
  final texts = <String>[];

  @override
  Future<void> image(Uint8List png, String name) async {}
  @override
  Future<void> text(String text) async => texts.add(text);
}

Future<void> openCustomer(WidgetTester tester, String id, {bool all = false}) async {
  await tap(tester, 'home-customers');
  if (all) await tap(tester, 'customers-all');
  await tap(tester, 'customer-$id');
}

void main() {
  testWidgets('who owes shows first with the total, and all of them can be searched', (tester) async {
    await pumpShop(tester, api: customersApi());
    await tap(tester, 'home-customers');
    expect(textOf(tester, 'customers-total'), '1,700.00 Birr');
    expect(find.text('Hassan'), findsNothing);
    expect(tester.getTopLeft(find.text('Chaltu')).dy, lessThan(tester.getTopLeft(find.text('Abebe')).dy));
    expect(find.text('Owes 1,200.00 Birr'), findsOneWidget);
    await tap(tester, 'customers-all');
    expect(find.text('Hassan'), findsOneWidget);
    expect(find.text('Owes nothing'), findsOneWidget);
    await enter(tester, 'customers-search', '0911');
    expect(find.text('Abebe'), findsOneWidget);
    expect(find.text('Chaltu'), findsNothing);
    await enter(tester, 'customers-search', 'nobody');
    expect(find.text('No customer found.'), findsOneWidget);
  });

  testWidgets('offline: add a customer, take money in two ways, and share the receipt', (tester) async {
    final sharer = SharedText();
    final api = await pumpShop(tester, api: customersApi(), sharer: sharer);
    api.sync.offline = true;
    await tap(tester, 'home-customers');
    await enter(tester, 'customers-search', '0933 445566');
    await tap(tester, 'customer-add');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('customer-phone'))).controller!.text, '0933 445566', reason: 'what was searched for');
    await tap(tester, 'customer-save');
    expect(find.text('Required'), findsOneWidget);
    await enter(tester, 'customer-name', 'Meron');
    await tap(tester, 'customer-save');
    expect(textOf(tester, 'customer-owed'), 'Owes nothing');
    expect(find.text('Nothing recorded yet.'), findsOneWidget);

    await goBack(tester);
    await enter(tester, 'customers-search', '');
    await tap(tester, 'customer-c1');
    await tap(tester, 'customer-collect');
    expect(textOf(tester, 'collect-owed'), 'Owes 500.00 Birr');
    expect(find.text('Record 500.00 Birr'), findsOneWidget, reason: 'starts with the whole debt');
    await enter(tester, 'collect-amount', '300');
    await tap(tester, 'pay-add');
    await enter(tester, 'pay-amount-0', '100');
    await enter(tester, 'pay-given-0', '150');
    await tap(tester, 'collect-save');
    expect(textOf(tester, 'receipt-change'), '50.00 Birr');
    expect(find.text('Received from: Abebe'), findsOneWidget);
    await tap(tester, 'receipt-share');
    await tap(tester, 'share-text');
    expect(
      sharer.texts.single,
      allOf(
        contains('ME-D01-000001'),
        contains('Received from: Abebe'),
        contains('Money received: 300.00 Birr\n\nCash: 100.00\nGiven by the customer: 150.00\nChange: 50.00\ntelebirr: 200.00\n\nStill owes: 200.00\n\n'),
      ),
    );
    await tap(tester, 'receipt-done');
    expect(textOf(tester, 'customer-owed'), 'Owes 200.00 Birr');
    expect(find.text('Money received ME-D01-000001'), findsOneWidget);
    expect(find.text('−300.00'), findsOneWidget);
    expect(textOf(tester, 'customer-history-error'), 'Connect to see the history.');

    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.customerBalances['c1']!['balanceSantim'], 20000);
    expect(api.sync.catalog[SyncedEntity.customers]!.values.map((c) => c['name']), contains('Meron'));
    await openCustomer(tester, 'c1');
    expect(textOf(tester, 'customer-owed'), 'Owes 200.00 Birr');
    expect(find.text('Money received ME-D01-000001'), findsOneWidget);
    expect(find.text('Owed before'), findsOneWidget);
  });

  testWidgets('more than the debt is kept as paid ahead, after a warning', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    await openCustomer(tester, 'c1');
    await tap(tester, 'customer-collect');
    await enter(tester, 'collect-amount', '');
    expect(enabled(tester, 'collect-save'), isFalse);
    await enter(tester, 'collect-amount', '7x');
    expect(find.text('Enter an amount, with up to 2 decimals.'), findsOneWidget);
    expect(enabled(tester, 'collect-save'), isFalse);
    await enter(tester, 'collect-amount', '700');
    await tap(tester, 'collect-save');
    expect(find.text('Abebe owes 500.00 Birr. The other 200.00 Birr will be kept as paid ahead.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.sync.customerEntries, hasLength(2), reason: 'nothing recorded yet');
    await tap(tester, 'collect-save');
    await tap(tester, 'collect-ahead-ok');
    expect(find.text('Paid ahead'), findsOneWidget);
    await tap(tester, 'receipt-done');
    expect(textOf(tester, 'customer-owed'), 'Paid 200.00 Birr ahead');
    // Once more, now that nothing is owed.
    await tap(tester, 'customer-collect');
    await enter(tester, 'collect-amount', '10');
    await tap(tester, 'collect-save');
    expect(find.text('Abebe owes nothing. The 10.00 Birr will be kept as paid ahead.'), findsOneWidget);
  });

  testWidgets('the same number or name is only a warning', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    await tap(tester, 'home-customers');
    await tap(tester, 'customer-add');
    await enter(tester, 'customer-name', 'Abebe son');
    await enter(tester, 'customer-phone', '0911 223344');
    await tap(tester, 'customer-save');
    expect(find.text('Abebe already has this phone number.'), findsOneWidget);
    await tap(tester, 'customer-open-existing');
    expect(textOf(tester, 'customer-owed'), 'Owes 500.00 Birr', reason: 'the one already here');
    await goBack(tester);
    await tap(tester, 'customer-add');
    await enter(tester, 'customer-name', 'hassan');
    await tap(tester, 'customer-save');
    expect(find.text('There is already a customer called Hassan.'), findsOneWidget);
    expect(find.text('Save anyway'), findsOneWidget);
    await tap(tester, 'customer-save');
    expect(textOf(tester, 'customer-owed'), 'Owes nothing');
    expect(api.sync.catalog[SyncedEntity.customers], hasLength(4));
  });

  testWidgets('a manager edits, sets a limit and archives', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    await openCustomer(tester, 'c3', all: true);
    await tap(tester, 'customer-edit');
    await enter(tester, 'customer-note', 'Near the bank');
    await enter(tester, 'customer-limit', '5000');
    await tap(tester, 'customer-save');
    expect(find.text('Credit limit: 5,000.00 Birr'), findsOneWidget);
    expect(find.text('Near the bank'), findsOneWidget);
    final sent = api.sync.writes.last;
    expect(sent.body, {'note': 'Near the bank', 'creditLimitSantim': 500000}, reason: 'only what changed');
    await tap(tester, 'customer-edit');
    await tap(tester, 'customer-archive');
    await goBack(tester);
    expect(find.text('Hassan'), findsNothing);
    await tap(tester, 'customers-archived');
    expect(find.text('Hassan'), findsOneWidget);
  });

  testWidgets('§5: a cashier who collects sees customers but can’t edit them; one who doesn’t, sees none', (tester) async {
    await pumpShop(tester, api: customersApi(), access: collector);
    await openCustomer(tester, 'c1');
    expect(find.byKey(const ValueKey('customer-collect')), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-edit')), findsNothing);
    await goBack(tester);
    expect(find.byKey(const ValueKey('customers-archived')), findsNothing);
  });

  testWidgets('§5: nobody who can’t sell on credit, collect or manage sees customers', (tester) async {
    final api = await pumpShop(tester, api: customersApi(), access: cashier);
    await tap(tester, 'home-customers');
    expect(find.byKey(const ValueKey('customers-not-allowed')), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-add')), findsNothing);
    expect(api.calls.where((c) => c.startsWith('entries')), isEmpty);
  });

  testWidgets('the history reads older entries a page at a time, and a payment opens its receipt', (tester) async {
    final api = customersApi()..historyPage = 2;
    api.sync
      ..oweElsewhere('c1', 30000, kind: 'sale', number: 'ME-D02-000007', at: DateTime(2026, 12, 11))
      ..oweElsewhere('c1', -10000, kind: 'payment', number: 'ME-D02-000008', at: DateTime(2026, 12, 12));
    await pumpShop(tester, api: api);
    await openCustomer(tester, 'c1');
    expect(textOf(tester, 'customer-owed'), 'Owes 700.00 Birr');
    expect(find.text('Sale ME-D02-000007'), findsOneWidget);
    expect(find.text('+300.00'), findsOneWidget);
    expect(find.text('Owes 800.00 Birr'), findsOneWidget, reason: 'after the sale');
    expect(find.text('Owed before'), findsNothing);
    await tap(tester, 'customer-history-more');
    expect(find.text('Owed before'), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-history-more')), findsNothing);
    await tester.tap(find.text('Money received ME-D02-000008'));
    await tester.pumpAndSettle();
    expect(find.text('Received from: Abebe'), findsOneWidget);
    expect(find.text('Still owes'), findsOneWidget);
    expect(find.text('700.00'), findsOneWidget);
  });

  testWidgets('money held for the owner says so, and changes nothing yet', (tester) async {
    final api = customersApi();
    api.sync.quarantineCustomers = true;
    await pumpShop(tester, api: api, access: collector);
    await openCustomer(tester, 'c1');
    await tap(tester, 'customer-collect');
    await tap(tester, 'collect-save');
    await tap(tester, 'receipt-done');
    await syncNow(tester);
    await openCustomer(tester, 'c1');
    expect(textOf(tester, 'customer-owed'), 'Owes 500.00 Birr');
    expect(find.textContaining('Waiting for the owner'), findsOneWidget);
  });

  testWidgets('the sync screen says what waits, in plain words', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    api.sync.offline = true;
    await tap(tester, 'home-customers');
    await tap(tester, 'customer-add');
    await enter(tester, 'customer-name', 'Meron');
    await tap(tester, 'customer-save');
    await tap(tester, 'customer-collect');
    await enter(tester, 'collect-amount', '20');
    await tap(tester, 'collect-save');
    await tap(tester, 'collect-ahead-ok');
    await tap(tester, 'receipt-done');
    await backHome(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-sync');
    expect(find.text('Add customer Meron'), findsOneWidget);
    expect(find.text('Money received ME-D01-000001'), findsOneWidget);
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
      api.sync.seedCustomer('c9', 'ወይዘሮ አልማዝ ገብረሥላሴ ወልደማርያም እና ቤተሰቦቻቸው', phone: '+251911000000', owedSantim: 1234567890, creditLimitSantim: 2000000000);
      await pumpShop(tester, api: api, language: language);
      await openCustomer(tester, 'c9');
      expect(find.text(l10n.customerOwes(l10n.moneyAmount('12,345,678.90'))), findsWidgets);
      await tap(tester, 'customer-collect');
      await tap(tester, 'pay-add');
      await enter(tester, 'pay-amount-0', '345678.90');
      await tap(tester, 'collect-save');
      expect(find.text(l10n.receiptStillOwes), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
