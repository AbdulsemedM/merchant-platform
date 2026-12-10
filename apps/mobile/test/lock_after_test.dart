import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';

import 'test_app.dart';

/// Almaz, an owner, unlocked on home.
Future<FakeApi> pumpOwner(WidgetTester tester, {FakeApi? api}) => pumpApp(
  tester,
  setUpPrefs('en'),
  session: signedIn,
  pins: {'u1': '1111'},
  unlocked: 'u1',
  api: api,
);

BusinessAccess withLockAfter(BusinessAccess a, int minutes) => BusinessAccess(
  membershipId: a.membershipId,
  businessWideRole: a.businessWideRole,
  permissionsByLocation: a.permissionsByLocation,
  deviceCode: a.deviceCode,
  lockAfterMinutes: minutes,
);

void main() {
  testWidgets("the app locks after the business's lock time", (tester) async {
    await pumpOwner(tester, api: FakeApi()..accessResult = withLockAfter(ownerAccess, 2));
    await tester.pump(const Duration(seconds: 90));
    expect(find.byKey(const ValueKey('home-business-name')), findsOneWidget);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text('Who is using the app?'), findsOneWidget);
  });

  testWidgets('an owner changes the lock time; the new time applies at once', (tester) async {
    final api = await pumpOwner(tester);
    await openSettings(tester);
    await scrollTo(tester, 'settings-lock-after');
    expect(find.text('After 5 min without a touch'), findsOneWidget);

    await tap(tester, 'settings-lock-after');
    await tap(tester, 'lock-after-1');
    expect(api.writes.single, {'op': 'setLockAfter', 'minutes': 1});
    expect(find.text('After 1 min without a touch'), findsOneWidget);

    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    expect(find.text('Who is using the app?'), findsOneWidget);
  });

  testWidgets('offline, the change is refused with a message and nothing changes', (tester) async {
    final api = await pumpOwner(tester);
    await openSettings(tester);
    await scrollTo(tester, 'settings-lock-after');
    api.writeError = const NetworkException();
    await tap(tester, 'settings-lock-after');
    await tap(tester, 'lock-after-10');
    expect(find.text('No internet connection. Connect and try again. Your saved work is safe.'), findsOneWidget);
    expect(find.text('After 5 min without a touch'), findsOneWidget);
  });

  testWidgets('only owners see it', (tester) async {
    final api = FakeApi()
      ..accessResult = const BusinessAccess(
        membershipId: 'm2',
        businessWideRole: null,
        permissionsByLocation: {
          'l1': {'employees.manage'},
        },
        deviceCode: 'D02',
      );
    await pumpOwner(tester, api: api);
    await openSettings(tester);
    await scrollTo(tester, 'sign-out');
    expect(find.byKey(const ValueKey('settings-employees')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-lock-after')), findsNothing);
  });

  test('the cache keeps the lock time, and a version 1 database gains the columns of schemas 2 and 3', () async {
    final db = memoryDatabase();
    await IdentityCache(db).saveAccess('u1', shop, withLockAfter(ownerAccess, 15));
    expect((await IdentityCache(db).access('u1', 'b1'))!.lockAfterMinutes, 15);
    await db.close();

    // A phone that installed schema 1 (no lock time yet).
    final old = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('CREATE TABLE cached_businesses (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, phone TEXT)');
            raw.execute(
              'CREATE TABLE cached_access (user_id TEXT NOT NULL, business_id TEXT NOT NULL, membership_id TEXT NOT NULL, '
              'business_wide_role TEXT, device_code TEXT NOT NULL, permissions_by_location TEXT NOT NULL, '
              'fetched_at INTEGER NOT NULL, PRIMARY KEY (user_id, business_id))',
            );
            raw.execute(
              'CREATE TABLE cached_locations (id TEXT NOT NULL PRIMARY KEY, business_id TEXT NOT NULL, kind TEXT NOT NULL, '
              'name TEXT NOT NULL, code TEXT NOT NULL, can_sell INTEGER NOT NULL, active INTEGER NOT NULL, '
              'version INTEGER NOT NULL, position INTEGER NOT NULL)',
            );
            raw.execute(
              "INSERT INTO cached_access VALUES ('u1', 'b1', 'm1', 'owner', 'D01', '{}', 0)",
            );
            raw.execute("INSERT INTO cached_businesses VALUES ('b1', 'Almaz Trading', NULL)");
            raw.execute("INSERT INTO cached_locations VALUES ('l1', 'b1', 'shop', 'Merkato shop', 'ME', 1, 1, 1, 0)");
            raw.userVersion = 1;
          },
        ),
        closeStreamsSynchronously: true,
      ),
    );
    expect((await IdentityCache(old).access('u1', 'b1'))!.lockAfterMinutes, 5, reason: 'old rows get the default');
    expect((await IdentityCache(old).locations('b1')).single.name, 'Merkato shop', reason: 'schema 3 keeps the locations');
    await old.close();
  });
}
