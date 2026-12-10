import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/core/api/models.dart';

import 'test_app.dart';

void main() {
  testWidgets('a new owner creates an account, says who they are, creates a business and lands on home', (tester) async {
    final api = await pumpApp(tester, {'settings.language': 'en'})
      ..password = null;

    await tap(tester, 'sign-in-create');
    await enter(tester, 'code-request-identifier', '0911000000');
    await tap(tester, 'code-request-continue');
    expect(find.text('Enter a valid email address.'), findsOneWidget, reason: 'an account starts with an email');

    await enter(tester, 'code-request-identifier', 'almaz@example.com');
    await tap(tester, 'code-request-continue');
    expect(find.text('We sent a code to the email linked to almaz@example.com.'), findsOneWidget);
    expect(find.text('Send a new code in 60 s'), findsOneWidget);

    await enter(tester, 'sign-in-code', '000000');
    expect(find.text('The code is not correct. 4 tries left.'), findsOneWidget);

    await enter(tester, 'sign-in-code', '123456');
    expect(find.text('About you'), findsOneWidget);

    await tap(tester, 'profile-save');
    expect(find.text('Required'), findsNWidgets(3), reason: 'name, phone and password');
    await enter(tester, 'profile-name', 'Almaz');
    await enter(tester, 'profile-phone', '0111');
    await enter(tester, 'profile-password', 'x' * 5);
    await tap(tester, 'profile-save');
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    await enter(tester, 'profile-password', sample1);
    await enter(tester, 'profile-password-confirm', sample3);
    await tap(tester, 'profile-save');
    expect(find.text("The passwords don't match."), findsOneWidget);
    await enter(tester, 'profile-password-confirm', sample1);
    await tap(tester, 'profile-save');
    // The password is set; the phone number is refused.
    expect(find.text('Enter an Ethiopian mobile number (09… or 07…).'), findsOneWidget);
    expect(api.password, sample1);
    expect(find.byKey(const ValueKey('profile-password')), findsNothing);
    await enter(tester, 'profile-phone', '0911000000');
    await tap(tester, 'profile-save');

    expect(find.textContaining("You don't belong to a business yet"), findsOneWidget);
    await tap(tester, 'create-business');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('business-phone'))).controller!.text, '0911000000');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('business-first-location'))).controller!.text, 'Main shop');
    await enter(tester, 'business-name', 'Almaz Trading');
    await tap(tester, 'business-create');

    expect(find.text('Choose a PIN'), findsOneWidget);
    await typePin(tester, '1234');
    await typePin(tester, '9999');
    expect(find.text("The PINs don't match. Try again."), findsOneWidget);
    await typePin(tester, '1234');
    await typePin(tester, '1234');

    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    expect(find.text('Almaz Trading'), findsOneWidget);
    expect(api.lastCreate, containsPair('firstLocationName', 'Main shop'));
    expect(api.calls, containsAllInOrder(['start almaz@example.com', 'verify 000000', 'verify 123456', 'setPassword']));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('business.selected.u1'), contains('Almaz Trading'));
  });

  testWidgets('an invited cashier accepts and goes straight to the business', (tester) async {
    final api = FakeApi()
      ..mine = const MyBusinesses(
        businesses: [],
        invitations: [Invitation(membershipId: 'm1', businessId: 'b9', businessName: 'Kebede Shop')],
      );
    await pumpApp(tester, {'settings.language': 'en'}, session: signedIn, api: api);

    expect(find.text('Kebede Shop invited you'), findsOneWidget);
    await tap(tester, 'accept-m1');
    await typePin(tester, '2580');
    await typePin(tester, '2580');
    expect(find.text('Kebede Shop'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
  });

  testWidgets('signing out clears the business and returns to sign-in', (tester) async {
    final api = await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'sign-out');

    expect(find.byKey(const ValueKey('sign-in-password')), findsOneWidget);
    expect(api.calls, contains('logout'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('business.selected.u1'), isNull);
  });

  testWidgets('switch business goes back to the list', (tester) async {
    final api = FakeApi()..mine = const MyBusinesses(businesses: [shop], invitations: []);
    await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1', api: api);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'switch-business');
    expect(find.text('Your businesses'), findsOneWidget);
    await tap(tester, 'business-b1');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
  });
}
