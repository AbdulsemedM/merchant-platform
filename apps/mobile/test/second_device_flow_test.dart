import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'test_app.dart';

/// Slice 1b acceptance criterion 2, on the phone: someone who signed up on
/// another phone signs in here with their phone number and password, and no
/// email is sent; then creates a business with one shop, sets a PIN and
/// reaches Home, in each language. (The API side is in
/// apps/api/test/passwords.e2e-spec.ts.)
void main() {
  for (final language in ['am', 'om', 'en']) {
    testWidgets('[$language] signs in with a phone number and password on a second phone and reaches Home', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      final api = FakeApi()
        // Signed up on the first phone: the profile is filled in already.
        ..user = UserProfile(id: 'u1', email: 'almaz@example.com', name: 'Almaz', phone: '0911000000', language: language);
      await pumpApp(tester, {'settings.language': language}, api: api);

      await enter(tester, 'sign-in-identifier', '0911000000');
      await enter(tester, 'sign-in-password', sampleWrong);
      await tap(tester, 'sign-in-submit');
      expect(find.text(l10n.errorInvalidCredentials), findsOneWidget);
      await enter(tester, 'sign-in-password', sample1);
      await tap(tester, 'sign-in-submit');

      // No "about you" step: the profile came with the account.
      expect(find.byKey(const ValueKey('profile-save')), findsNothing);
      expect(find.text(l10n.noBusinessYet('almaz@example.com')), findsOneWidget);
      await tap(tester, 'create-business');
      expect(tester.widget<TextField>(find.byKey(const ValueKey('business-first-location'))).controller!.text, l10n.mainShopDefault);
      await enter(tester, 'business-name', 'Almaz Trading');
      await tap(tester, 'business-create');

      expect(find.text(l10n.pinSetTitle), findsOneWidget);
      await typePin(tester, '2580');
      await typePin(tester, '2580');

      expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
      expect(find.text('Almaz Trading'), findsOneWidget);
      expect(api.lastCreate, containsPair('firstLocationName', l10n.mainShopDefault));
      expect(api.calls.where((c) => c.startsWith('start') || c.startsWith('verify')), isEmpty, reason: 'no email');
      expect(api.calls.where((c) => c.startsWith('updateMe')), isEmpty);
    });
  }
}
