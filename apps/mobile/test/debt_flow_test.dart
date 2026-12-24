import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'customers_flow_test.dart' show SharedText, collector, customersApi, openCustomer;
import 'sales_helpers.dart';
import 'test_app.dart';

// Slice 6 on the phone: old debts, corrections, cancelling a payment, the
// statement, a detail two people changed, and the owner's review
// (docs/slices/06-customers-credit.md §3.5–§3.7, §4.6, §9).

Future<void> menu(WidgetTester tester, String item) async {
  await tap(tester, 'customer-menu');
  await tap(tester, item);
}

/// Abebe paid 300.00 of 500.00 on another phone, today.
FakeApi paidApi() {
  final api = customersApi();
  api.sync.oweElsewhere('c1', -30000, kind: 'payment', at: DateTime.now().subtract(const Duration(minutes: 5)), number: 'ME-D02-000001');
  return api;
}

Map<String, Object?> paymentBody() => {
  'id': 'pay-1',
  'customerId': 'c1',
  'locationId': 'l1',
  'number': 'ME-D02-000009',
  'totalSantim': 20000,
  'payments': [
    {'id': 'pay-1-a', 'method': 'cash', 'amountSantim': 20000},
  ],
  'occurredAt': DateTime(2026, 12, 23, 14).toUtc().toIso8601String(),
};

Map<String, Object?> openingBody() => {
  'id': 'entry-9',
  'customerId': 'c1',
  'locationId': 'l1',
  'kind': 'opening',
  'amountSantim': 90000,
  'note': 'Page 12',
  'occurredAt': DateTime(2026, 12, 23, 14).toUtc().toIso8601String(),
};

void main() {
  testWidgets('offline: what they already owed is entered once', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    api.sync.offline = true;
    await openCustomer(tester, 'c3', all: true);
    await menu(tester, 'customer-opening');
    await tap(tester, 'debt-save');
    expect(find.text('Enter an amount, with up to 2 decimals.'), findsOneWidget);
    await enter(tester, 'debt-amount', '900');
    expect(textOf(tester, 'debt-after'), 'After this: Owes 900.00 Birr');
    await tap(tester, 'debt-save');
    expect(textOf(tester, 'customer-owed'), 'Owes 900.00 Birr');
    expect(find.text('Owed before'), findsOneWidget);
    await tap(tester, 'customer-menu');
    expect(find.byKey(const ValueKey('customer-opening')), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    api.sync.offline = false;
    await syncNow(tester);
    expect(api.sync.customerBalances['c3']!['balanceSantim'], 90000);
  });

  testWidgets('a correction needs a reason, and Other a note', (tester) async {
    final api = await pumpShop(tester, api: customersApi());
    await openCustomer(tester, 'c1');
    await menu(tester, 'customer-correct');
    await enter(tester, 'debt-amount', '600');
    await tap(tester, 'debt-save');
    expect(find.byKey(const ValueKey('debt-reason-error')), findsOneWidget);
    await tap(tester, 'debt-wont_be_paid');
    expect(find.text('At most 500.00 Birr.'), findsOneWidget);
    await tap(tester, 'debt-more');
    expect(find.byKey(const ValueKey('debt-wont_be_paid')), findsNothing, reason: 'only a debt that goes down isn’t paid');
    await tap(tester, 'debt-less');
    await enter(tester, 'debt-amount', '200');
    await tap(tester, 'debt-other');
    await tap(tester, 'debt-save');
    expect(find.text('Add a note for Other.'), findsOneWidget);
    expect(api.sync.customerEntries, hasLength(2));
    await tap(tester, 'debt-wont_be_paid');
    await tap(tester, 'debt-save');
    expect(textOf(tester, 'customer-owed'), 'Owes 300.00 Birr');
    expect(find.text('Won’t be paid'), findsOneWidget);
    expect(api.sync.customerEntries.last, containsPair('reason', 'wont_be_paid'));
  });

  testWidgets('entered on another phone before: the sync screen says so', (tester) async {
    final api = customersApi();
    await pumpShop(tester, api: api);
    api.sync.offline = true;
    await openCustomer(tester, 'c3', all: true);
    await menu(tester, 'customer-opening');
    await enter(tester, 'debt-amount', '900');
    await tap(tester, 'debt-save');
    api.sync.oweElsewhere('c3', 80000);
    api.sync.offline = false;
    await syncNow(tester);
    await tap(tester, 'sync-indicator');
    expect(find.text('What Hassan already owed'), findsOneWidget);
    expect(find.textContaining('What they already owed was entered before.'), findsOneWidget);
  });

  testWidgets('someone who only collects can’t correct or cancel', (tester) async {
    await pumpShop(tester, api: paidApi(), access: collector);
    await openCustomer(tester, 'c1');
    expect(find.byKey(const ValueKey('customer-menu')), findsNothing);
    await tester.tap(find.text('Money received ME-D02-000001'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('payment-cancel')), findsNothing);
  });

  group('cancelling a payment (§4.4)', () {
    Future<FakeApi> openPayment(WidgetTester tester) async {
      final api = await pumpShop(tester, api: paidApi());
      await openCustomer(tester, 'c1');
      expect(textOf(tester, 'customer-owed'), 'Owes 200.00 Birr');
      await tester.tap(find.text('Money received ME-D02-000001'));
      await tester.pumpAndSettle();
      return api;
    }

    Future<void> cancel(WidgetTester tester) async {
      await tap(tester, 'payment-cancel');
      await enter(tester, 'reason-field', 'Typed twice');
      await tap(tester, 'payment-cancel-confirm');
    }

    testWidgets('criterion 7: with a reason, the debt is back at once', (tester) async {
      final api = await openPayment(tester);
      await tap(tester, 'payment-cancel');
      expect(find.text('300.00 Birr is added back to what Abebe owes. This can’t be undone.'), findsOneWidget);
      await tap(tester, 'payment-cancel-confirm');
      expect(find.text('Say why it is cancelled.'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(api.writes, isEmpty);
      await cancel(tester);
      expect(api.writes.single, containsPair('reason', 'Typed twice'));
      expect(find.text('Payment cancelled.'), findsOneWidget);
      expect(textOf(tester, 'customer-owed'), 'Owes 500.00 Birr');
      expect(find.text('Payment ME-D02-000001 cancelled'), findsOneWidget);
      await tester.tap(find.text('Money received ME-D02-000001'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byKey(const ValueKey('payment-cancel')), findsNothing);
    });

    testWidgets('offline it says to connect; cancelled elsewhere meanwhile, it isn’t cancelled twice', (tester) async {
      final api = await openPayment(tester);
      api.sync.offline = true;
      await cancel(tester);
      expect(find.text('Connect to cancel this payment.'), findsOneWidget);
      expect(enabled(tester, 'payment-cancel'), isTrue);
      api.sync
        ..offline = false
        ..cancelPayment('entry-3');
      await cancel(tester);
      expect(find.text('This payment was already cancelled.'), findsOneWidget);
      expect(textOf(tester, 'customer-owed'), 'Owes 500.00 Birr');
      expect(api.sync.customerBalances['c1']!['balanceSantim'], 50000);
    });

    testWidgets('one not sent yet has to be sent first', (tester) async {
      final api = await pumpShop(tester, api: customersApi());
      api.sync.offline = true;
      await openCustomer(tester, 'c1');
      await tap(tester, 'customer-collect');
      await tap(tester, 'collect-save');
      expect(find.byKey(const ValueKey('payment-cancel')), findsNothing, reason: 'right after, it’s only a receipt');
      await tap(tester, 'receipt-done');
      await tester.tap(find.text('Money received ME-D01-000001'));
      await tester.pumpAndSettle();
      await tap(tester, 'payment-cancel');
      expect(find.text('Connect to cancel this payment.'), findsOneWidget);
      expect(find.byKey(const ValueKey('reason-field')), findsNothing);
    });
  });

  group('the statement (§3.6)', () {
    testWidgets('this month, last month and all, shared as text', (tester) async {
      final sharer = SharedText();
      final api = customersApi();
      final now = DateTime.now();
      api.sync
        ..oweElsewhere('c3', 40000, at: DateTime(now.year - 2, 3, 5))
        ..oweElsewhere('c3', -10000, kind: 'payment', at: now.subtract(const Duration(minutes: 1)), number: 'ME-D02-000001');
      api.historyPage = 1;
      await pumpShop(tester, api: api, sharer: sharer);
      await openCustomer(tester, 'c3');
      await tap(tester, 'customer-statement');
      expect(find.text('At the start'), findsOneWidget);
      expect(find.text('Owes 400.00 Birr'), findsOneWidget);
      expect(find.text('Owed before'), findsNothing);
      await tap(tester, 'statement-lastMonth');
      expect(find.text('Nothing in this period.'), findsOneWidget);
      await tap(tester, 'statement-all');
      expect(find.text('Owed before'), findsOneWidget);
      expect(find.text('−100.00'), findsOneWidget);
      await tap(tester, 'statement-share');
      expect(find.byKey(const ValueKey('share-image')), findsOneWidget);
      await tap(tester, 'share-text');
      expect(sharer.texts.single, allOf(startsWith('Almaz Trading\nStatement\nHassan\n'), endsWith('At the end: Owes 300.00 Birr')));
    });

    testWidgets('offline it says to connect, and this phone’s own entries are sent first', (tester) async {
      final api = await pumpShop(tester, api: customersApi());
      api.sync.offline = true;
      await openCustomer(tester, 'c1');
      await tap(tester, 'customer-collect');
      await tap(tester, 'collect-save');
      await tap(tester, 'receipt-done');
      await tap(tester, 'customer-statement');
      expect(textOf(tester, 'statement-error'), 'Connect to make a statement.');
      expect(enabled(tester, 'statement-share'), isFalse);
      api.sync.offline = false;
      await tap(tester, 'statement-retry');
      expect(find.text('Money received ME-D01-000001'), findsOneWidget);
      expect(find.byKey(const ValueKey('statement-missing')), findsNothing);
    });

    testWidgets('one the owner still has to accept isn’t in it, and the person is told', (tester) async {
      final api = await pumpShop(tester, api: customersApi());
      api.sync.quarantineCustomers = true;
      await openCustomer(tester, 'c1');
      await tap(tester, 'customer-collect');
      await tap(tester, 'collect-save');
      await tap(tester, 'receipt-done');
      await tap(tester, 'customer-statement');
      expect(textOf(tester, 'statement-missing'), '1 entry made on this phone isn’t recorded yet, so it isn’t here.');
    });

    testWidgets('a very long one is shared as text only', (tester) async {
      final sharer = SharedText();
      final api = customersApi();
      final now = DateTime.now();
      for (var i = 160; i > 0; i--) {
        api.sync.oweElsewhere('c3', 100, kind: 'sale', at: now.subtract(Duration(seconds: i)), number: 'ME-D02-${'$i'.padLeft(6, '0')}');
      }
      await pumpShop(tester, api: api, sharer: sharer);
      await openCustomer(tester, 'c3');
      await tap(tester, 'customer-statement');
      await tap(tester, 'statement-all');
      await tap(tester, 'statement-share');
      expect('→'.allMatches(sharer.texts.single), hasLength(160));
      expect(sharer.texts.single, endsWith('At the end: Owes 160.00 Birr'));
    });
  });

  group('criterion 8: two people changed the same detail', () {
    Future<FakeApi> conflict(WidgetTester tester) async {
      final api = await pumpShop(tester, api: customersApi());
      api.sync.offline = true;
      await openCustomer(tester, 'c1');
      await tap(tester, 'customer-edit');
      await enter(tester, 'customer-limit', '700');
      await enter(tester, 'customer-note', 'Mine');
      await tap(tester, 'customer-save');
      api.sync.changeCatalogElsewhere(SyncedEntity.customers, 'c1', {'creditLimitSantim': 90000});
      api.sync.offline = false;
      await syncNow(tester);
      await tap(tester, 'sync-indicator');
      expect(textOf(tester, 'sync-state'), '1 change needs your attention');
      expect(find.text('Choose which stays'), findsOneWidget);
      expect(find.text('Not accepted'), findsNothing, reason: 'nobody refused it');
      expect(find.text('Abebe was changed on another phone too. Which one stays?'), findsOneWidget);
      expect(find.text('Credit limit'), findsOneWidget);
      expect(find.text('Yours: 700.00 Birr'), findsOneWidget);
      expect(find.text('The other: 900.00 Birr'), findsOneWidget);
      expect(find.text('Note'), findsNothing, reason: 'only one of them changed it');
      return api;
    }

    testWidgets('keep mine', (tester) async {
      final api = await conflict(tester);
      await tap(tester, 'conflict-mine');
      expect(textOf(tester, 'sync-state'), 'All changes sent');
      final c = api.sync.catalog[SyncedEntity.customers]!['c1']!;
      expect((c['creditLimitSantim'], c['note']), (70000, 'Mine'));
    });

    testWidgets('keep the other', (tester) async {
      final api = await conflict(tester);
      await tap(tester, 'conflict-theirs');
      expect(textOf(tester, 'sync-state'), 'All changes sent');
      expect(find.byKey(const ValueKey('sync-notice')), findsNothing, reason: 'they chose it');
      final c = api.sync.catalog[SyncedEntity.customers]!['c1']!;
      expect((c['creditLimitSantim'], c['note']), (90000, 'Mine'));
    });
  });

  group('the owner’s review (§4.6)', () {
    testWidgets('a sale on credit: who owes what, and it counts once accepted', (tester) async {
      final api = customersApi();
      api.sync.hold(
        SyncedEntity.sales,
        {
          ...api.sync.saleBody('s1', 'oil', 2000, at: DateTime(2026, 12, 23, 14), number: 'ME-D02-000014'),
          'customerId': 'c1',
          'customerName': 'Abebe',
          'creditSantim': 19000,
          'payments': <Object?>[],
        },
        details: {'permission': 'sales.credit'},
      );
      await pumpShop(tester, api: api);
      await tap(tester, 'home-review');
      expect(find.text('Sale ME-D02-000014 · Abebe'), findsOneWidget);
      await tap(tester, 'held-held-1');
      expect(textOf(tester, 'review-reason'), 'Dawit didn’t have permission to sell on credit when this arrived.');
      expect(find.text('Owes 500.00 Birr'), findsOneWidget);
      expect(find.text('On credit'), findsOneWidget);
      await tap(tester, 'review-accept');
      expect(api.sync.customerBalances['c1']!['balanceSantim'], 69000);
    });

    testWidgets('money received', (tester) async {
      final api = customersApi();
      api.sync.hold(SyncedEntity.customerPayments, paymentBody(), details: {'permission': 'payments.customer_collect'});
      await pumpShop(tester, api: api);
      await tap(tester, 'home-review');
      expect(find.text('Money received ME-D02-000009 · Abebe'), findsOneWidget);
      expect(find.text('200.00'), findsOneWidget);
      await tap(tester, 'held-held-1');
      expect(find.text('Received from: Abebe'), findsOneWidget);
      expect(find.text('Still owes'), findsNothing, reason: 'not known until it’s recorded');
      await tap(tester, 'review-customer');
      expect(textOf(tester, 'customer-owed'), 'Owes 500.00 Birr');
      await goBack(tester);
      await tap(tester, 'review-accept');
      expect(api.sync.customerBalances['c1']!['balanceSantim'], 30000);
    });

    testWidgets('an old debt entered twice can only be dismissed', (tester) async {
      final api = customersApi();
      api.sync.hold(SyncedEntity.customerEntries, openingBody(), details: {'permission': 'customers.manage'});
      await pumpShop(tester, api: api);
      await tap(tester, 'home-review');
      expect(find.text('Owed before · Abebe'), findsOneWidget);
      await tap(tester, 'held-held-1');
      expect(textOf(tester, 'review-debt'), '+900.00');
      expect(find.text('Page 12'), findsOneWidget);
      await tap(tester, 'review-accept');
      expect(textOf(tester, 'review-refused'), 'What they already owed was entered before. Correct the debt instead. You can dismiss this.');
      await tap(tester, 'review-dismiss');
      await enter(tester, 'reason-field', 'Twice');
      await tap(tester, 'review-dismiss-confirm');
      expect(api.sync.customerBalances['c1']!['balanceSantim'], 50000);
    });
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
      api.sync
        ..seedCustomer('c0', 'ሀ ወይዘሮ አልማዝ ገብረሥላሴ ወልደማርያም', phone: '+251911000000', owedSantim: 1234567890)
        ..oweElsewhere('c0', -100, kind: 'payment', at: DateTime.now().subtract(const Duration(minutes: 1)), number: 'ME-D02-000001')
        ..hold(SyncedEntity.customerEntries, {...openingBody(), 'customerId': 'c0', 'amountSantim': 1234567890});
      await pumpShop(tester, api: api, language: language);
      await tap(tester, 'home-review');
      await tap(tester, 'held-held-1');
      await backHome(tester);
      await openCustomer(tester, 'c0');
      await tap(tester, 'customer-statement');
      await tap(tester, 'statement-all');
      expect(find.text(l10n.statementEnd), findsOneWidget);
      await goBack(tester);
      await tester.tap(find.text(l10n.customerPaymentNumber('ME-D02-000001')));
      await tester.pumpAndSettle();
      await tap(tester, 'payment-cancel');
      await tester.tap(find.text(l10n.paymentCancelKeep));
      await tester.pumpAndSettle();
      await goBack(tester);
      await menu(tester, 'customer-correct');
      await enter(tester, 'debt-amount', '12345678');
      await tap(tester, 'debt-wont_be_paid');
      await tap(tester, 'debt-save');
      expect(tester.takeException(), isNull);
    });
  }
}
