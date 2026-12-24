import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/session_store.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';

import 'test_app.dart';

const kebede = Session(
  tokens: Tokens(accessToken: 'a2', refreshToken: 'r2'),
  user: UserProfile(id: 'u2', email: 'kebede@example.com', name: 'Kebede', phone: '+251911000002', language: 'en'),
);

/// Two people share the shop phone; both have a PIN and a business.
Future<FakeApi> pumpSharedPhone(WidgetTester tester, {FakeApi? api}) => pumpApp(
  tester,
  {...setUpPrefs('en'), ...setUpPrefs('en', userId: 'u2')},
  sessions: [signedIn, kebede],
  pins: {'u1': '1111', 'u2': '2222'},
  api: api,
);

void main() {
  testWidgets('opening the app asks who is using it; each person unlocks with their own PIN', (tester) async {
    await pumpSharedPhone(tester);
    expect(find.text('Who is using the app?'), findsOneWidget);
    expect(find.text('Almaz'), findsOneWidget);
    expect(find.text('Kebede'), findsOneWidget);

    await tap(tester, 'lock-user-u2');
    await typePin(tester, '1111');
    expect(find.byKey(const ValueKey('lock-error')), findsOneWidget, reason: "Almaz's PIN doesn't open Kebede's account");

    await typePin(tester, '2222');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);

    await tap(tester, 'home-lock');
    expect(find.text('Who is using the app?'), findsOneWidget);
    await tap(tester, 'lock-user-u1');
    await typePin(tester, '1111');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
  });

  testWidgets('offline, each person still unlocks with their own PIN and gets their own access', (tester) async {
    // Both opened the business online before; Kebede is a cashier.
    final db = memoryDatabase();
    await tester.runAsync(() async {
      final cache = IdentityCache(db);
      await cache.saveAccess('u1', shop, ownerAccess);
      await cache.saveAccess(
        'u2',
        shop,
        const BusinessAccess(membershipId: 'm2', businessWideRole: null, permissionsByLocation: {'l1': {'sales.create'}}, deviceCode: 'D01'),
      );
    });
    final api = FakeApi()..offline = true;
    await pumpApp(
      tester,
      {...setUpPrefs('en'), ...setUpPrefs('en', userId: 'u2')},
      sessions: [signedIn, kebede],
      pins: {'u1': '1111', 'u2': '2222'},
      api: api,
      db: db,
    );

    await tap(tester, 'lock-user-u1');
    await typePin(tester, '1111');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    await openSettings(tester);
    await scrollTo(tester, 'settings-locations');
    expect(find.byKey(const ValueKey('settings-locations')), findsOneWidget, reason: 'the owner keeps administration offline');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, 'home-lock');
    await tap(tester, 'lock-user-u2');
    await typePin(tester, '1111');
    expect(find.byKey(const ValueKey('lock-error')), findsOneWidget, reason: "Almaz's PIN doesn't open Kebede's account offline either");
    await typePin(tester, '2222');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    await openSettings(tester);
    await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-locations')), findsNothing, reason: "the cashier gets their own access, not the owner's");
    expect(api.calls.where((c) => c == 'access b1'), hasLength(2), reason: 'each unlock tried the server first');
  });

  testWidgets("a screen reader can name the pad's delete and confirm buttons", (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSharedPhone(tester);
    await tap(tester, 'lock-user-u1');
    expect(find.bySemanticsLabel('Delete the last digit'), findsOneWidget);
    expect(find.bySemanticsLabel('Confirm the PIN'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the fifth wrong PIN pauses the pad', (tester) async {
    await pumpSharedPhone(tester);
    await tap(tester, 'lock-user-u1');
    for (var i = 0; i < 5; i++) {
      await typePin(tester, '0000');
    }
    expect(find.byKey(const ValueKey('lock-wait')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pin-1'))).onPressed, isNull);
  });

  testWidgets('forgot PIN removes that person from the phone and goes to sign-in', (tester) async {
    await pumpSharedPhone(tester);
    await tap(tester, 'lock-user-u1');
    await tap(tester, 'lock-forgot');
    expect(find.text('Enter your email or phone number'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('business.selected.u1'), isNull);
    expect(prefs.getString('business.selected.u2'), isNotNull, reason: "Kebede's choices stay");
  });

  testWidgets('another person can sign in from the lock screen', (tester) async {
    final api = FakeApi()
      ..user = const UserProfile(id: 'u3', email: 'sara@example.com', name: 'Sara', phone: '+251911000003', language: 'en')
      ..mine = const MyBusinesses(businesses: [shop], invitations: []);
    await pumpSharedPhone(tester, api: api);
    await tap(tester, 'lock-another-account');
    await enter(tester, 'sign-in-identifier', 'sara@example.com');
    await enter(tester, 'sign-in-password', sample1);
    await tap(tester, 'sign-in-submit');
    await tap(tester, 'business-b1');
    await typePin(tester, '3333');
    await typePin(tester, '3333');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);

    await tap(tester, 'home-lock');
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Almaz'), findsOneWidget);
  });

  testWidgets('locks itself after 5 minutes without a touch', (tester) async {
    await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    await tester.pump(const Duration(minutes: 4));
    await tester.tap(find.byKey(const ValueKey('home-business-name')).hitTestable(), warnIfMissed: false);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 4));
    expect(find.text('Who is using the app?'), findsNothing, reason: 'the touch restarted the timer');
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.text('Who is using the app?'), findsOneWidget);
  });

  testWidgets('a person removed from the business is told why and sent to the list', (tester) async {
    final api = FakeApi()
      ..accessError = const ApiException(403, 'access_removed', '')
      ..mine = const MyBusinesses(businesses: [], invitations: []);
    await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1', api: api);
    expect(find.text('Your access to Almaz Trading was removed.'), findsOneWidget);
    expect(find.text('Your businesses'), findsOneWidget);
  });

  testWidgets('the business switcher on home changes business', (tester) async {
    final api = FakeApi()
      ..mine = const MyBusinesses(businesses: [shop, BusinessSummary(id: 'b2', name: 'Almaz Wholesale')], invitations: []);
    await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1', api: api);
    await tap(tester, 'home-switch-business');
    await tap(tester, 'switch-to-b2');
    expect(find.text('Almaz Wholesale'), findsOneWidget);
    expect(api.calls, contains('access b2'));
  });
}
