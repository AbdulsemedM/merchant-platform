import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/pin_vault.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';

import 'lock_flow_test.dart' show kebede;
import 'test_app.dart';

void main() {
  group('vault', () {
    late InMemoryPinStorage storage;
    late PinVault vault;
    setUp(() {
      storage = InMemoryPinStorage();
      vault = testVault(storage);
    });

    test('off by default; needs a PIN first', () async {
      expect(await vault.biometricEnabled('u1'), isFalse);
      expect(() => vault.setBiometric('u1', enabled: true), throwsStateError);
    });

    test('changing the PIN keeps it on; losing the PIN takes it away', () async {
      await vault.setPin('u1', '1111');
      await vault.setBiometric('u1', enabled: true);
      await vault.setPin('u1', '2222');
      expect(await vault.biometricEnabled('u1'), isTrue);

      await vault.remove('u1');
      await vault.setPin('u1', '3333');
      expect(await vault.biometricEnabled('u1'), isFalse, reason: 'a PIN set after sign-in again starts with it off');
    });

    test('a matching biometric clears the wrong-PIN count and pause, like the right PIN', () async {
      await vault.setPin('u1', '1111');
      for (var i = 0; i < 5; i++) {
        await vault.check('u1', '0000');
      }
      expect(storage.records['u1']!.lockedUntil, isNotNull);
      await vault.biometricPassed('u1');
      expect(storage.records['u1']!.failures, 0);
      expect(storage.records['u1']!.lockedUntil, isNull);
      expect(await vault.check('u1', '1111'), isA<PinOk>());
    });
  });

  /// A database where Almaz (u1) is an owner of [shop], as after opening it online.
  Future<AppDatabase> ownerOnPhone(WidgetTester tester) async {
    final db = memoryDatabase();
    await tester.runAsync(() => IdentityCache(db).saveAccess('u1', shop, ownerAccess));
    return db;
  }

  group('lock screen', () {
    testWidgets('a person with fingerprint unlock is asked for it at once and gets in', (tester) async {
      final vault = testVault();
      final db = await ownerOnPhone(tester);
      final biometrics = FakeBiometrics()..isAvailable = true;
      await pumpApp(
        tester,
        {...setUpPrefs('en'), ...setUpPrefs('en', userId: 'u2')},
        sessions: [signedIn, kebede],
        pins: {'u1': '1111', 'u2': '2222'},
        vault: vault,
        biometrics: biometrics,
        db: db,
      );
      await tester.runAsync(() => vault.setBiometric('u1', enabled: true));

      await tap(tester, 'lock-user-u1');
      expect(biometrics.prompts, ["Confirm it's Almaz"]);
      expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    });

    testWidgets('if the fingerprint fails, the PIN still works; others are never asked', (tester) async {
      final vault = testVault();
      final db = await ownerOnPhone(tester);
      final biometrics = FakeBiometrics()
        ..isAvailable = true
        ..passes = false;
      await pumpApp(
        tester,
        {...setUpPrefs('en'), ...setUpPrefs('en', userId: 'u2')},
        sessions: [signedIn, kebede],
        pins: {'u1': '1111', 'u2': '2222'},
        vault: vault,
        biometrics: biometrics,
        db: db,
      );
      await tester.runAsync(() => vault.setBiometric('u1', enabled: true));

      await tap(tester, 'lock-user-u2');
      expect(biometrics.prompts, isEmpty, reason: 'Kebede did not turn it on');
      expect(find.byKey(const ValueKey('lock-biometric')), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await tap(tester, 'lock-user-u1');
      expect(biometrics.prompts, hasLength(1));
      expect(find.text('Enter your PIN'), findsOneWidget, reason: 'still locked');
      await tap(tester, 'lock-biometric');
      expect(biometrics.prompts, hasLength(2), reason: 'the button asks again');

      await typePin(tester, '1111');
      expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    });
  });

  testWidgets('someone who is no longer an owner is not asked, and the setting is cleared', (tester) async {
    final vault = testVault();
    final biometrics = FakeBiometrics()..isAvailable = true;
    final db = memoryDatabase();
    await tester.runAsync(
      () => IdentityCache(db).saveAccess('u1', shop, const BusinessAccess(
        membershipId: 'm1',
        businessWideRole: 'manager',
        permissionsByLocation: {},
        deviceCode: 'D01',
      )),
    );
    await pumpApp(
      tester,
      {...setUpPrefs('en'), ...setUpPrefs('en', userId: 'u2')},
      sessions: [signedIn, kebede],
      pins: {'u1': '1111', 'u2': '2222'},
      vault: vault,
      biometrics: biometrics,
      db: db,
    );
    await tester.runAsync(() => vault.setBiometric('u1', enabled: true));

    await tap(tester, 'lock-user-u1');
    expect(biometrics.prompts, isEmpty);
    expect(find.byKey(const ValueKey('lock-biometric')), findsNothing);
    expect(await tester.runAsync(() => vault.biometricEnabled('u1')), isFalse);
  });

  group('settings', () {
    Future<(PinVault, FakeBiometrics)> pumpUnlocked(WidgetTester tester, {bool available = true, FakeApi? api}) async {
      final vault = testVault();
      final biometrics = FakeBiometrics()..isAvailable = available;
      await pumpApp(
        tester,
        setUpPrefs('en'),
        session: signedIn,
        pins: {'u1': '1111'},
        unlocked: 'u1',
        vault: vault,
        biometrics: biometrics,
        api: api,
      );
      await openSettings(tester);
      return (vault, biometrics);
    }

    testWidgets('hidden on a phone without a saved fingerprint', (tester) async {
      await pumpUnlocked(tester, available: false);
      await scrollTo(tester, 'sign-out');
      expect(find.byKey(const ValueKey('settings-biometric')), findsNothing);
    });

    testWidgets('only owners are offered it', (tester) async {
      final cashier = FakeApi()
        ..accessResult = const BusinessAccess(
          membershipId: 'm3',
          businessWideRole: null,
          permissionsByLocation: {
            'l1': {'sales.create'},
          },
          deviceCode: 'D03',
        );
      await pumpUnlocked(tester, api: cashier);
      await scrollTo(tester, 'sign-out');
      expect(find.byKey(const ValueKey('settings-biometric')), findsNothing);
    });

    testWidgets('turning it on warns about shared fingerprints and needs a match', (tester) async {
      final (vault, biometrics) = await pumpUnlocked(tester);

      await tap(tester, 'settings-biometric');
      expect(find.textContaining("Anyone whose fingerprint is saved on this phone"), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(biometrics.prompts, isEmpty);

      biometrics.passes = false;
      await tap(tester, 'settings-biometric');
      await tap(tester, 'biometric-confirm');
      expect(await tester.runAsync(() => vault.biometricEnabled('u1')), isFalse, reason: 'no match, stays off');

      biometrics.passes = true;
      await tap(tester, 'settings-biometric');
      await tap(tester, 'biometric-confirm');
      expect(await tester.runAsync(() => vault.biometricEnabled('u1')), isTrue);

      await tap(tester, 'settings-biometric');
      expect(await tester.runAsync(() => vault.biometricEnabled('u1')), isFalse, reason: 'turning off needs nothing');
      expect(biometrics.prompts, hasLength(2));
    });
  });
}
