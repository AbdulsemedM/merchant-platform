import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'test_app.dart';

/// Slice 1b on the phone: passwords, and email codes only to create an
/// account or reset a password. (The API side is in
/// apps/api/test/passwords.e2e-spec.ts.)
void main() {
  /// An account made on another phone: name and phone filled in.
  FakeApi existing({String language = 'en'}) => FakeApi()
    ..user = UserProfile(id: 'u1', email: 'almaz@example.com', name: 'Almaz', phone: '+251911000000', language: language)
    ..newAccount = false
    ..mine = const MyBusinesses(businesses: [shop], invitations: []);

  for (final language in ['am', 'om', 'en']) {
    testWidgets('[$language] creates an account: email, code, name, phone and password', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      final api = await pumpApp(tester, {'settings.language': language})
        ..password = null;

      await reveal(tester, 'sign-in-create');
      expect(find.text(l10n.createAccountAction), findsOneWidget);
      await tap(tester, 'sign-in-create');
      await enter(tester, 'code-request-identifier', 'almaz@example.com');
      await tap(tester, 'code-request-continue');
      await enter(tester, 'sign-in-code', '123456');

      expect(find.text(l10n.profileTitle), findsOneWidget);
      await enter(tester, 'profile-name', 'Almaz');
      await enter(tester, 'profile-phone', '0911000000');
      await enter(tester, 'profile-password', sampleCommon);
      await enter(tester, 'profile-password-confirm', sampleCommon);
      await tap(tester, 'profile-save');
      expect(find.text(l10n.errorPasswordTooCommon), findsOneWidget);

      await enter(tester, 'profile-password', sampleEthiopic);
      await enter(tester, 'profile-password-confirm', sampleEthiopic);
      await tap(tester, 'profile-save');
      expect(find.text(l10n.noBusinessYet('almaz@example.com')), findsOneWidget);
      expect(api.password, sampleEthiopic);
    });
  }

  testWidgets('a wrong password and too many tries say so, with the way out', (tester) async {
    final api = existing();
    await pumpApp(tester, {'settings.language': 'en'}, api: api);

    await tap(tester, 'sign-in-submit');
    expect(find.text('Required'), findsNWidgets(2));

    await enter(tester, 'sign-in-identifier', 'nobody@example.com');
    await enter(tester, 'sign-in-password', sample1);
    await tap(tester, 'sign-in-submit');
    expect(find.text('The email, phone or password is not correct.'), findsOneWidget);

    api.passwordError = const ApiException(429, 'too_many_requests', '', {'retryAfter': 790});
    await enter(tester, 'sign-in-password', sample1);
    await tap(tester, 'sign-in-submit');
    expect(find.text('Too many tries. Try again in 14 min, or use Forgot password?'), findsOneWidget);
  });

  testWidgets('forgot password: a code, a new password, signed in; no skipping it', (tester) async {
    final api = existing();
    await pumpApp(tester, {'settings.language': 'en'}, api: api);

    await enter(tester, 'sign-in-identifier', '0911 000 000');
    await tap(tester, 'sign-in-forgot');
    expect(find.text('Forgot password'), findsOneWidget);
    await tap(tester, 'code-request-continue');
    expect(api.calls, contains('start 0911 000 000'), reason: 'what was typed on sign-in comes along');
    await enter(tester, 'sign-in-code', '123456');

    expect(find.text('Choose a password'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    await enter(tester, 'set-password-password', sample2);
    await enter(tester, 'set-password-password-confirm', sample3);
    await tap(tester, 'set-password-save');
    expect(find.text("The passwords don't match."), findsOneWidget);

    await enter(tester, 'set-password-password-confirm', sample2);
    await tap(tester, 'set-password-save');
    expect(api.password, sample2);
    expect(find.text('Your businesses'), findsOneWidget);
  });

  testWidgets('an account without a password chooses one after its next code', (tester) async {
    final api = existing()..password = null;
    await pumpApp(tester, {'settings.language': 'en'}, api: api);

    // It can't sign in with a password yet: Create account (or Forgot password) with its email.
    await tap(tester, 'sign-in-create');
    await enter(tester, 'code-request-identifier', 'almaz@example.com');
    await tap(tester, 'code-request-continue');
    await enter(tester, 'sign-in-code', '123456');

    expect(find.text('Choose a password'), findsOneWidget, reason: 'the profile is complete; only the password is missing');
    await enter(tester, 'set-password-password', sample1);
    await enter(tester, 'set-password-password-confirm', sample1);
    await tap(tester, 'set-password-save');
    expect(find.text('Your businesses'), findsOneWidget);
  });

  testWidgets('an account that has a password just signs in after a code', (tester) async {
    final api = existing();
    await pumpApp(tester, {'settings.language': 'en'}, api: api);

    await tap(tester, 'sign-in-create');
    await enter(tester, 'code-request-identifier', 'almaz@example.com');
    await tap(tester, 'code-request-continue');
    await enter(tester, 'sign-in-code', '123456');

    expect(find.text('Your businesses'), findsOneWidget);
    expect(api.calls, isNot(contains('setPassword')));
  });

  testWidgets('an expired password step asks for a new code, then the password again', (tester) async {
    final api = existing();
    await pumpApp(tester, {'settings.language': 'en'}, api: api);

    await tap(tester, 'sign-in-forgot');
    await enter(tester, 'code-request-identifier', 'almaz@example.com');
    await tap(tester, 'code-request-continue');
    await enter(tester, 'sign-in-code', '123456');

    api.spentTokens.add('token-123456'); // 15 minutes went by
    await enter(tester, 'set-password-password', sample2);
    await enter(tester, 'set-password-password-confirm', sample2);
    await tap(tester, 'set-password-save');
    expect(find.text('This step has expired. Start again: request a new code.'), findsOneWidget);

    api.code = '654321';
    await tap(tester, 'password-new-code');
    await enter(tester, 'sign-in-code', '654321');
    expect(find.text('Choose a password'), findsOneWidget);
    await enter(tester, 'set-password-password', sample2);
    await enter(tester, 'set-password-password-confirm', sample2);
    await tap(tester, 'set-password-save');
    expect(api.password, sample2);
    expect(find.text('Your businesses'), findsOneWidget);
  });

  testWidgets('Settings → Change password needs the current one', (tester) async {
    final api = existing()..user = signedInUser;
    await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1', api: api);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'settings-change-password');

    await enter(tester, 'change-password-current', sampleWrong);
    await enter(tester, 'change-password-password', sample2);
    await enter(tester, 'change-password-password-confirm', sample2);
    await tap(tester, 'change-password-save');
    expect(find.text('The current password is not correct.'), findsOneWidget);
    expect(api.password, sample1);

    await enter(tester, 'change-password-current', sample1);
    await tap(tester, 'change-password-save');
    expect(find.text('Password changed.'), findsOneWidget);
    expect(api.password, sample2);
    expect(find.byKey(const ValueKey('change-password-save')), findsNothing);
  });
}
