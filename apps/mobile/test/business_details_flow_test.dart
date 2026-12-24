import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/sales/sales.dart';
import 'package:stock_mobile/core/utils/date_display.dart';
import 'package:stock_mobile/features/sales/receipt.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'sales_helpers.dart';
import 'test_app.dart';

// What receipts say about the business, and where the owner sets it (docs/slices/05-sales.md §3.4).

Future<void> openDetails(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.settings));
  await tester.pumpAndSettle();
  await tap(tester, 'settings-business');
}

String fieldText(WidgetTester tester, String key) => tester.widget<TextField>(find.byKey(ValueKey(key))).controller!.text;

void main() {
  test('a receipt has the address, phone and TIN when they are set, and no empty lines when not', () {
    final sale = Sale(
      id: 's',
      locationId: 'l1',
      number: 'ME-D01-000001',
      taxIncluded: true,
      taxSantim: 0,
      totalSantim: 100,
      actorUserId: 'u1',
      occurredAt: DateTime(2026, 12, 24, 9, 5),
      lines: const [],
      payments: const [],
    );
    List<String> head(BusinessSummary business) => Receipt.of(
      sale,
      business: business,
      location: 'Merkato shop',
      l10n: lookupAppLocalizations(const Locale('en')),
      dates: const DateDisplay(languageCode: 'en', calendar: CalendarSystem.gregorian),
    ).head;

    expect(
      head(const BusinessSummary(id: 'b', name: 'A', phone: '+251911223344', city: 'Addis Ababa', address: 'Merkato', tin: '0012345678')),
      ['Merkato, Addis Ababa', '+251911223344', 'TIN: 0012345678', 'Merkato shop', 'ME-D01-000001', '24 December 2026 09:05'],
    );
    expect(head(const BusinessSummary(id: 'b', name: 'A', city: 'Adama')).first, 'Adama');
    expect(head(const BusinessSummary(id: 'b', name: 'A')).first, 'Merkato shop');
  });

  testWidgets('the owner sets them; the next receipt and the other phones have them', (tester) async {
    final api = await pumpShop(tester);
    await openDetails(tester);
    expect(fieldText(tester, 'details-name'), 'Almaz Trading');

    // Name and phone are needed.
    await enter(tester, 'details-name', ' ');
    await tap(tester, 'details-save');
    expect(find.text('Required'), findsNWidgets(2));
    expect(api.writes, isEmpty);

    await enter(tester, 'details-name', 'Almaz & Sons');
    await enter(tester, 'details-phone', '0911223344');
    await enter(tester, 'details-address', ' Merkato, Military Tera ');
    await enter(tester, 'details-tin', '0012345678');
    api.writeError = const ApiException(400, 'invalid_phone', '');
    await tap(tester, 'details-save');
    expect(textOf(tester, 'details-error'), 'Enter an Ethiopian mobile number (09… or 07…).');
    await tap(tester, 'details-save');
    // Only what changed is sent: the city wasn't touched.
    expect(api.writes.last, {
      'op': 'updateBusiness',
      'name': 'Almaz & Sons',
      'phone': '0911223344',
      'address': 'Merkato, Military Tera',
      'tin': '0012345678',
    });
    expect(find.text('Saved. New receipts show it.'), findsOneWidget);

    await backHome(tester);
    expect(textOf(tester, 'home-business-name'), 'Almaz & Sons');
    await tap(tester, 'home-sell');
    await tap(tester, 'sell-oil');
    await tap(tester, 'sell-pay');
    await tap(tester, 'pay-complete');
    expect(find.text('Merkato, Military Tera'), findsOneWidget);
    expect(find.text('TIN: 0012345678'), findsOneWidget);

    // Another phone, which still had the old ones, pulls them. Then the TIN is removed there.
    await tester.pumpWidget(const SizedBox());
    await pumpShop(tester, api: api);
    expect(textOf(tester, 'home-business-name'), 'Almaz & Sons');
    await openDetails(tester);
    expect(fieldText(tester, 'details-tin'), '0012345678');
    await enter(tester, 'details-tin', '');
    await tap(tester, 'details-save');
    expect(api.writes.last, {'op': 'updateBusiness', 'tin': ''});
    expect(api.sync.business, containsPair('tin', null));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('business.selected.u1'), allOf(contains('Military Tera'), isNot(contains('0012345678'))));
  });

  testWidgets('offline nothing is lost; saving without a change sends nothing', (tester) async {
    final api = shopApi()..sync.business = {'phone': '+251911223344'};
    await pumpShop(tester, api: api);
    await openDetails(tester);
    api.sync.offline = true;
    await enter(tester, 'details-city', 'Adama');
    await tap(tester, 'details-save');
    expect(textOf(tester, 'details-error'), startsWith('No internet connection.'));
    expect(fieldText(tester, 'details-city'), 'Adama');
    await enter(tester, 'details-city', '');
    await tap(tester, 'details-save');
    expect(find.byKey(const ValueKey('details-save')), findsNothing);
    expect(api.writes, isEmpty);
  });

  testWidgets('only owners see it', (tester) async {
    await pumpShop(tester, access: cashier);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-business')), findsNothing);
  });

  for (final language in ['am', 'om']) {
    testWidgets('in the person’s language [$language]', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      await pumpShop(tester, language: language);
      await openDetails(tester);
      expect(find.text(l10n.businessDetailsHelp), findsOneWidget);
      await scrollTo(tester, 'details-save');
      expect(find.text(l10n.businessTinField), findsOneWidget);
    });
  }
}
