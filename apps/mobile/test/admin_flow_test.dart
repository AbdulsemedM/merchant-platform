import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';

import 'test_app.dart';

/// Almaz is unlocked and on home in her business.
Future<FakeApi> pumpOwner(WidgetTester tester, {FakeApi? api}) => pumpApp(
  tester,
  setUpPrefs('en'),
  session: signedIn,
  pins: {'u1': '1111'},
  unlocked: 'u1',
  api: api,
);

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

/// Scrolls the page until the widget with [key] is built.
Future<void> scrollTo(WidgetTester tester, String key) async {
  if (find.byKey(ValueKey(key)).evaluate().isNotEmpty) return;
  await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).hitTestable().first);
}

/// Picks [item] from the dropdown with [key].
Future<void> choose(WidgetTester tester, String key, String item) async {
  await tap(tester, key);
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

const kebedeMember = Member(
  id: 'm2',
  userId: 'u2',
  email: 'kebede@example.com',
  name: 'Kebede',
  status: MemberStatus.active,
  locations: {'l1': Role.cashier},
  version: 3,
);

const ownerMember = Member(
  id: 'm1',
  userId: 'u1',
  email: 'almaz@example.com',
  name: 'Almaz',
  status: MemberStatus.active,
  businessWideRole: Role.owner,
  version: 1,
);

const otherOwner = Member(
  id: 'm9',
  userId: 'u9',
  email: 'tsehay@example.com',
  name: 'Tsehay',
  status: MemberStatus.active,
  businessWideRole: Role.owner,
  version: 1,
);

/// A manager at l1, as the server computes it from the template.
const managerAccess = BusinessAccess(
  membershipId: 'm2',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {
      'sales.create',
      'sales.discount',
      'prices.change',
      'payments.customer_collect',
      'payments.supplier_pay',
      'expenses.record',
      'stock.view',
      'stock.receive',
      'stock.adjust',
      'stock.count',
      'transfers.approve',
      'reports.location',
      'employees.manage',
    },
  },
  deviceCode: 'D02',
);

void main() {
  group('settings', () {
    testWidgets('an owner sees the business administration links', (tester) async {
      await pumpOwner(tester);
      await openSettings(tester);
      for (final link in ['settings-locations', 'settings-employees', 'settings-devices', 'settings-change-pin']) {
        await scrollTo(tester, link);
        expect(find.byKey(ValueKey(link)), findsOneWidget);
      }
    });

    testWidgets('a manager sees only employees; a cashier sees none', (tester) async {
      final api = FakeApi()..accessResult = managerAccess;
      await pumpOwner(tester, api: api);
      await openSettings(tester);
      await scrollTo(tester, 'settings-change-pin');
      expect(find.byKey(const ValueKey('settings-employees')), findsOneWidget);
      expect(find.byKey(const ValueKey('settings-locations')), findsNothing);
      expect(find.byKey(const ValueKey('settings-devices')), findsNothing);
    });

    testWidgets('a cashier sees no administration, only their PIN', (tester) async {
      final api = FakeApi()
        ..accessResult = const BusinessAccess(
          membershipId: 'm3',
          businessWideRole: null,
          permissionsByLocation: {
            'l1': {'sales.create', 'payments.customer_collect', 'stock.view'},
          },
          deviceCode: 'D03',
        );
      await pumpOwner(tester, api: api);
      await openSettings(tester);
      await scrollTo(tester, 'settings-change-pin');
      expect(find.byKey(const ValueKey('settings-employees')), findsNothing);
      expect(find.byKey(const ValueKey('settings-locations')), findsNothing);
    });
  });

  group('locations', () {
    testWidgets('adding a warehouse: selling is off by default, a taken code shows a suggestion', (tester) async {
      final api = await pumpOwner(tester);
      await openSettings(tester);
      await tap(tester, 'settings-locations');
      expect(find.text('Merkato shop'), findsOneWidget);
      expect(find.text('ME · Shop · Sells'), findsOneWidget);

      await tap(tester, 'location-add');
      await tap(tester, 'location-kind-warehouse');
      await enter(tester, 'location-name', 'Back store');
      await enter(tester, 'location-code', 'm');
      await tap(tester, 'location-save');
      expect(find.text('Use 2 to 4 letters or digits.'), findsOneWidget);
      expect(api.writes, isEmpty);

      await enter(tester, 'location-code', 'me');
      api.writeError = const ApiException(409, 'location_code_taken', '', {'suggestion': 'BA'});
      await tap(tester, 'location-save');
      expect(find.text('Another location uses this code. Try BA.'), findsOneWidget);
      expect(api.writes.single, containsPair('canSell', false));
      expect(api.writes.single, containsPair('kind', LocationKind.warehouse));
      expect(api.writes.single, containsPair('code', 'ME'), reason: 'codes are sent in capitals');

      await enter(tester, 'location-code', 'BA');
      await tap(tester, 'location-save');
      expect(api.writes.last['id'], api.writes.first['id'], reason: 'a retry reuses the id, so it never makes two');
      expect(find.text('Back store'), findsOneWidget, reason: 'back on the list, which reloaded');
    });

    testWidgets('editing sends only what changed, with the version it started from', (tester) async {
      final api = await pumpOwner(tester);
      await openSettings(tester);
      await tap(tester, 'settings-locations');
      await tap(tester, 'location-l1');
      await tap(tester, 'location-active');
      await tap(tester, 'location-save');
      expect(api.writes.single, {
        'op': 'updateLocation',
        'id': 'l1',
        'version': 1,
        'name': null,
        'code': null,
        'canSell': null,
        'active': false,
      });
    });

    testWidgets('someone else changed it meanwhile', (tester) async {
      final api = await pumpOwner(tester);
      await openSettings(tester);
      await tap(tester, 'settings-locations');
      await tap(tester, 'location-l1');
      await enter(tester, 'location-name', 'Merkato');
      api.writeError = const ApiException(412, 'version_conflict', '');
      await tap(tester, 'location-save');
      expect(find.text('Someone else changed this. Go back and try again.'), findsOneWidget);
    });
  });

  group('employees', () {
    testWidgets('inviting a cashier for one shop', (tester) async {
      final api = await pumpOwner(tester);
      await openSettings(tester);
      await tap(tester, 'settings-employees');
      await tap(tester, 'member-invite');

      await enter(tester, 'member-email', 'kebede');
      await tap(tester, 'member-save');
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);

      await enter(tester, 'member-email', ' Kebede@Example.com ');
      await enter(tester, 'member-name', 'Kebede');
      await tap(tester, 'member-save');
      expect(find.text('Choose a role for the whole business or for at least one location.'), findsOneWidget);

      await choose(tester, 'location-role-l1', 'Cashier');
      await tap(tester, 'member-save');
      expect(api.writes.single, {
        'op': 'invite',
        'email': 'kebede@example.com',
        'name': 'Kebede',
        'role': null,
        'locations': {'l1': Role.cashier},
        'overrides': <String, bool>{},
      });
      expect(find.text('Invitation sent to kebede@example.com.'), findsOneWidget);
      expect(find.text('Invited, not accepted yet'), findsOneWidget);
    });

    testWidgets('an owner gives a personal permission and makes someone a business-wide manager', (tester) async {
      final api = FakeApi()..memberList = [ownerMember, kebedeMember];
      await pumpOwner(tester, api: api);
      await openSettings(tester);
      await tap(tester, 'settings-employees');
      expect(find.text('Cashier · Merkato shop'), findsOneWidget);
      await tap(tester, 'member-m2');

      await tap(tester, 'access-whole');
      await tap(tester, 'business-role-manager');
      await tap(tester, 'member-permissions');
      await choose(tester, 'override-sales.discount', 'Allowed');
      await tap(tester, 'member-save');
      expect(api.writes.single, {
        'op': 'updateMember',
        'id': 'm2',
        'version': 3,
        'name': null,
        'role': Role.manager,
        'locations': <String, Role>{},
        'overrides': {'sales.discount': true},
        'status': null,
      });
    });

    testWidgets('deactivating asks first; the last owner is refused with a reason', (tester) async {
      final api = FakeApi()..memberList = [ownerMember, kebedeMember];
      await pumpOwner(tester, api: api);
      await openSettings(tester);
      await tap(tester, 'settings-employees');
      await tap(tester, 'member-m2');

      await tap(tester, 'member-deactivate');
      expect(find.text('Kebede will lose access to Almaz Trading right away. Their history is kept.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.writes, isEmpty);

      await tap(tester, 'member-deactivate');
      api.writeError = const ApiException(409, 'last_owner', '');
      await tap(tester, 'confirm-ok');
      expect(api.writes.single, containsPair('status', MemberStatus.deactivated));
      expect(find.text('A business needs at least one owner.'), findsOneWidget);
    });

    testWidgets('nobody deactivates themselves from here', (tester) async {
      final api = FakeApi()..memberList = [ownerMember];
      await pumpOwner(tester, api: api);
      await openSettings(tester);
      await tap(tester, 'settings-employees');
      await tap(tester, 'member-m1');
      expect(find.byKey(const ValueKey('member-deactivate')), findsNothing);
    });

    testWidgets("a manager can't change an owner, or give business-wide roles", (tester) async {
      final api = FakeApi()
        ..accessResult = managerAccess
        ..memberList = [otherOwner, kebedeMember];
      await pumpOwner(tester, api: api);
      await openSettings(tester);
      await tap(tester, 'settings-employees');

      await tap(tester, 'member-m9');
      expect(find.text("Only an owner can change this person's access."), findsOneWidget);
      expect(find.byKey(const ValueKey('member-save')), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tap(tester, 'member-m2');
      expect(find.byKey(const ValueKey('access-whole')), findsNothing);
      await tap(tester, 'member-permissions');
      await tap(tester, 'override-costs.view');
      expect(find.text('Allowed'), findsNothing, reason: "a manager can't give what they don't have");
    });
  });

  group('devices', () {
    testWidgets('removing another phone asks first and warns about unsent work; this phone has no remove', (tester) async {
      final api = FakeApi()
        ..deviceList = [
          Device(deviceId: 'this', code: 'D01', model: 'Tecno Spark', lastSeenAt: DateTime(2026, 12, 1), userNames: const ['Almaz']),
          Device(deviceId: 'd2', code: 'D02', lastSeenAt: DateTime(2026, 12, 1), userNames: const ['Kebede']),
        ];
      await pumpApp(
        tester,
        {...setUpPrefs('en'), 'device.id': 'this'},
        session: signedIn,
        pins: {'u1': '1111'},
        unlocked: 'u1',
        api: api,
      );
      await openSettings(tester);
      await tap(tester, 'settings-devices');
      expect(find.text('This phone'), findsOneWidget);
      expect(find.text('D02 · Phone'), findsOneWidget);
      expect(find.text('Used by Kebede'), findsOneWidget);
      expect(find.byKey(const ValueKey('device-revoke-this')), findsNothing);

      await tap(tester, 'device-revoke-d2');
      expect(
        find.text("Everyone on this phone is signed out of Almaz Trading. Work on it that hasn't been sent yet will be lost."),
        findsOneWidget,
      );
      await tap(tester, 'confirm-ok');
      expect(api.writes.single, {'op': 'revoke', 'id': 'd2'});
    });
  });

  testWidgets('changing the PIN needs the current one; the new one then unlocks', (tester) async {
    await pumpOwner(tester);
    await openSettings(tester);
    await tap(tester, 'settings-change-pin');
    expect(find.text('Enter your current PIN'), findsOneWidget);

    await typePin(tester, '9999');
    expect(find.text('Wrong PIN.'), findsOneWidget);
    await typePin(tester, '1111');
    expect(find.text('Choose a PIN'), findsOneWidget);
    await typePin(tester, '2468');
    await typePin(tester, '2460');
    expect(find.text("The PINs don't match. Try again."), findsOneWidget);
    await typePin(tester, '2468');
    await typePin(tester, '2468');
    expect(find.text('Your PIN was changed.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'home-lock');
    await tap(tester, 'lock-user-u1');
    await typePin(tester, '1111');
    expect(find.text('Wrong PIN.'), findsOneWidget);
    await typePin(tester, '2468');
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
  });
}
