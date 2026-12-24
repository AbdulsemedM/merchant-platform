import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/review/held_command.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'sales_helpers.dart';
import 'test_app.dart';

// Slice 5 (sales) on the phone: the owner decides on what the server held
// back (docs/slices/05-sales.md §3.6, §4.7, §10).

final at = DateTime(2026, 12, 23, 14, 30);

/// Dawit sold 2 bottles at 90.00 without the permission to change prices, and took one back.
FakeApi heldSaleApi({bool withReturn = true}) {
  final api = shopApi();
  api.sync.hold(
    SyncedEntity.sales,
    api.sync.saleBody('sale-1', 'oil', 2000, at: at, number: 'ME-D02-000014', priceSantim: 9000, priceReason: 'Regular customer'),
    details: {'permission': 'sales.discount'},
  );
  if (withReturn) api.sync.hold(SyncedEntity.saleReturns, returnBody('ret-1', 'sale-1', 'ME-D02-000015', santim: 9000));
  return api;
}

Map<String, Object?> returnBody(String id, String saleId, String number, {required int santim}) => {
  'id': id,
  'saleId': saleId,
  'locationId': 'l1',
  'number': number,
  'reason': 'Leaking',
  'taxSantim': 0,
  'totalSantim': santim,
  'lines': [
    {'id': '$id-line', 'saleLineId': '$saleId-line', 'quantityMilli': 1000, 'restock': true, 'taxSantim': 0, 'totalSantim': santim},
  ],
  'payments': [
    {'id': '$id-pay', 'method': 'cash', 'amountSantim': santim},
  ],
  'occurredAt': at.add(const Duration(hours: 1)).toUtc().toIso8601String(),
};

Map<String, Object?> movementBody(String id, {required String kind, String? note}) => {
  'id': id,
  'locationId': 'l1',
  'productId': 'oil',
  'kind': kind,
  if (kind == 'adjustment') ...{'direction': 'out', 'reason': 'damaged'},
  'productUnitId': 'oil-carton',
  'factorMilli': 12000,
  'enteredMilli': 3000,
  if (kind == 'opening') 'unitCostSantim': 90000,
  'note': ?note,
  'occurredAt': at.toUtc().toIso8601String(),
};

Future<void> openHeld(WidgetTester tester, String id) async {
  if (find.byKey(const ValueKey('home-review')).evaluate().isNotEmpty) await tap(tester, 'home-review');
  await tap(tester, id);
}

void main() {
  testWidgets('criterion 8: the owner accepts a held sale, and its return with it', (tester) async {
    final api = await pumpShop(tester, api: heldSaleApi());
    expect(find.text('2 records for you to review'), findsOneWidget);
    await tap(tester, 'home-review');
    expect(find.text('Sale ME-D02-000014'), findsOneWidget);
    expect(find.text('180.00'), findsOneWidget);
    expect(find.textContaining('Dawit · D02'), findsNWidgets(2));

    await openHeld(tester, 'held-held-1');
    expect(
      textOf(tester, 'review-reason'),
      'Dawit didn’t have permission to change a price or give a discount when this arrived.',
    );
    expect(find.text('ዘይት 1 ሊትር: sold at 90.00, the set price is 95.00 · Regular customer'), findsOneWidget);
    expect(find.text('2 bottle × 90.00'), findsOneWidget);
    expect(find.text('ዘይት 1 ሊትር: 1 bottle'), findsOneWidget, reason: 'the return is decided with it');

    await tap(tester, 'review-accept');
    expect(find.text('Accepted and recorded. Its return too.'), findsOneWidget);
    expect(find.text('Nothing to review.'), findsOneWidget);
    expect(api.sync.sales['sale-1']!['returns'], hasLength(1));
    // The stock it changed was pulled at once.
    await backHome(tester);
    expect(find.byKey(const ValueKey('home-review')), findsNothing);
    await tap(tester, 'home-stock');
    expect(find.textContaining('99 bottle'), findsOneWidget);
  });

  testWidgets('dismissing needs a reason, and records nothing', (tester) async {
    final api = await pumpShop(tester, api: heldSaleApi());
    await openHeld(tester, 'held-held-1');
    await tap(tester, 'review-dismiss');
    expect(find.text('It won’t be recorded, and this can’t be undone. Its return is dismissed too.'), findsOneWidget);
    await tap(tester, 'review-dismiss-confirm');
    expect(find.text('Say why it is dismissed.'), findsOneWidget);
    expect(api.writes, isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.writes, isEmpty);

    await tap(tester, 'review-dismiss');
    await enter(tester, 'reason-field', ' Entered twice ');
    await tap(tester, 'review-dismiss-confirm');
    expect(api.writes.single, {'op': 'dismiss', 'id': 'held-1', 'note': 'Entered twice'});
    expect(find.text('Dismissed. It stays in the log. Its return too.'), findsOneWidget);
    expect(find.text('Nothing to review.'), findsOneWidget);
    expect(api.sync.sales, isEmpty);
  });

  testWidgets('a return whose sale waits leads to the sale', (tester) async {
    await pumpShop(tester, api: heldSaleApi());
    await openHeld(tester, 'held-held-2');
    expect(textOf(tester, 'review-reason'), 'Its sale is held for review too.');
    expect(find.byKey(const ValueKey('review-accept')), findsNothing);
    expect(find.byKey(const ValueKey('review-dismiss')), findsOneWidget);
    await tap(tester, 'review-open-sale');
    expect(find.text('Sale ME-D02-000014'), findsOneWidget);
    await tap(tester, 'review-accept');
    expect(find.text('Nothing to review.'), findsOneWidget);
  });

  testWidgets('a return of more than was sold can be accepted: the money is gone', (tester) async {
    final api = shopApi();
    api.sync.sellElsewhere('far', 'oil', 1000, at: at);
    api.sync.hold(SyncedEntity.saleReturns, returnBody('ret-9', 'far', 'ME-D02-000016', santim: 9500), reason: 'return_exceeds_sale');
    await pumpShop(tester, api: api);
    expect(find.text('1 record for you to review'), findsOneWidget);
    await openHeld(tester, 'held-held-1');
    expect(textOf(tester, 'review-reason'), 'This gives back more than was left of the sale.');
    expect(find.text('ዘይት 1 ሊትር: 1 bottle'), findsOneWidget);
    await tap(tester, 'review-open-sale');
    expect(find.text('1 bottle × 95.00'), findsOneWidget);
    await goBack(tester);
    await tap(tester, 'review-accept');
    expect(api.sync.sales['far']!['returns'], hasLength(1));
  });

  testWidgets('stock changes; one that can’t be recorded stays and can be dismissed', (tester) async {
    final api = shopApi();
    api.sync
      ..hold(SyncedEntity.stockMovements, movementBody('m1', kind: 'adjustment', note: 'Fell off the shelf'))
      ..hold(SyncedEntity.stockMovements, movementBody('m2', kind: 'opening'), reason: 'actor_deactivated')
      ..hold(SyncedEntity.stockCounts, {
        'id': 'c1',
        'locationId': 'l1',
        'scope': 'picked',
        'startedAt': at.toUtc().toIso8601String(),
        'finishedAt': at.toUtc().toIso8601String(),
        'lines': [
          {'productId': 'oil', 'productUnitId': 'oil-carton', 'factorMilli': 12000, 'enteredMilli': 8000, 'expectedMilli': 100000},
        ],
      });
    await pumpShop(tester, api: api);

    await openHeld(tester, 'held-held-1');
    expect(textOf(tester, 'review-quantity'), '−3 carton');
    expect(find.text('Reason: Damaged'), findsOneWidget);
    expect(find.text('Fell off the shelf'), findsOneWidget);
    expect(find.text('Location: Merkato shop'), findsOneWidget);
    await tap(tester, 'review-accept');
    expect(api.sync.stockBalances['l1/oil'], containsPair('quantityMilli', 64000));

    await openHeld(tester, 'held-held-2');
    expect(textOf(tester, 'review-reason'), 'Dawit no longer had access to the business when this arrived.');
    expect(textOf(tester, 'review-quantity'), '+3 carton');
    expect(find.text('Cost: 900.00'), findsOneWidget);
    api.writeError = const ApiException(409, 'opening_exists', '');
    await tap(tester, 'review-accept');
    expect(textOf(tester, 'review-refused'), endsWith('You can dismiss this.'));
    api.writeError = const ApiException(422, 'command_invalid', '');
    await tap(tester, 'review-accept');
    expect(textOf(tester, 'review-refused'), 'This can’t be recorded any more. You can dismiss it.');
    await tap(tester, 'review-dismiss');
    await enter(tester, 'reason-field', 'Already entered');
    await tap(tester, 'review-dismiss-confirm');

    await openHeld(tester, 'held-held-3');
    expect(find.textContaining('8 carton counted, '), findsOneWidget);
    expect(find.textContaining('100 bottle'), findsOneWidget);
    await tap(tester, 'review-accept');
    expect(find.text('Nothing to review.'), findsOneWidget);
  });

  testWidgets('offline, and something reviewed on another phone meanwhile', (tester) async {
    final api = await pumpShop(tester, api: heldSaleApi(withReturn: false));
    await openHeld(tester, 'held-held-1');
    api.sync.offline = true;
    await tap(tester, 'review-accept');
    expect(textOf(tester, 'review-refused'), startsWith('No internet connection.'));
    expect(enabled(tester, 'review-accept'), isTrue);

    api.sync
      ..offline = false
      ..held.clear();
    await tap(tester, 'review-accept');
    expect(find.text('This was already reviewed.'), findsOneWidget);
    expect(find.text('Nothing to review.'), findsOneWidget);
  });

  testWidgets('offline from the start, the list says to connect', (tester) async {
    final api = await pumpShop(tester, api: heldSaleApi(withReturn: false));
    await tap(tester, 'home-review');
    api.sync.offline = true;
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Connect to the internet to review these.'), findsOneWidget);
    api.sync.offline = false;
    await tap(tester, 'review-again');
    expect(find.byKey(const ValueKey('review-error')), findsNothing);
    expect(find.text('Sale ME-D02-000014'), findsOneWidget);
  });

  testWidgets('more waits than one answer holds', (tester) async {
    final api = heldSaleApi(withReturn: false)..sync.heldTotal = 130;
    await pumpShop(tester, api: api);
    expect(find.text('130 records for you to review'), findsOneWidget);
    await tap(tester, 'home-review');
    expect(find.text('The first 1 of 130. The others show once these are reviewed.'), findsOneWidget);
  });

  testWidgets('only owners are asked to review', (tester) async {
    final api = await pumpShop(tester, api: heldSaleApi(), access: cashier);
    expect(find.byKey(const ValueKey('home-review')), findsNothing);
    expect(api.calls, isNot(contains('held')));
  });

  testWidgets('one this app can’t read can still be dismissed', (tester) async {
    final api = shopApi();
    api.sync.hold(SyncedEntity.sales, {'id': 'odd', 'number': 'ME-D02-000001', 'occurredAt': at.toUtc().toIso8601String()});
    expect(HeldCommand.fromJson(api.sync.held.single).sale, isNull);
    await pumpShop(tester, api: api);
    await openHeld(tester, 'held-held-1');
    await tap(tester, 'review-dismiss');
    await enter(tester, 'reason-field', 'Unreadable');
    await tap(tester, 'review-dismiss-confirm');
    expect(find.text('Nothing to review.'), findsOneWidget);
  });

  for (final language in ['am', 'om']) {
    testWidgets('reviewing in the person’s language [$language]', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      await pumpShop(tester, api: heldSaleApi(), language: language);
      expect(find.text(l10n.homeReview(2)), findsOneWidget);
      await openHeld(tester, 'held-held-1');
      expect(find.text(l10n.reviewNoDiscount('Dawit')), findsOneWidget);
      await tap(tester, 'review-dismiss');
      expect(find.text(l10n.reviewDismissTitle), findsOneWidget);
      await enter(tester, 'reason-field', 'x');
      await tap(tester, 'review-dismiss-confirm');
      expect(find.text(l10n.reviewNone), findsOneWidget);
    });
  }
}
