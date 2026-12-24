import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/session_store.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';
import 'package:synclane/synclane.dart';
import 'package:synclane_drift/synclane_drift.dart';

import 'sales_helpers.dart' show textOf;
import 'test_app.dart';

// Slice 2 acceptance criteria on the phone (spec §10): 1, 3, 5, 6, 8, 9.

const abebe = Session(
  tokens: Tokens(accessToken: 'a2', refreshToken: 'r2'),
  user: UserProfile(id: 'u2', email: 'abebe@example.com', name: 'Abebe', phone: '+251911000002', language: 'en'),
);

const kiosk = BusinessSummary(id: 'b2', name: 'Piassa Kiosk');

/// Almaz, owner of [shop], unlocked on Home.
Future<FakeApi> pumpOwner(WidgetTester tester, {FakeApi? api, String language = 'en', AppDatabase? db}) => pumpApp(
  tester,
  setUpPrefs(language),
  session: signedIn,
  pins: {'u1': '1111'},
  unlocked: 'u1',
  api: api,
  db: db,
);

/// Settings, by its icon: its tooltip is in the person's language.
Future<void> openSettingsAnyLanguage(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.settings));
  await tester.pumpAndSettle();
}

Future<void> openLocations(WidgetTester tester) async {
  await openSettingsAnyLanguage(tester);
  await tap(tester, 'settings-locations');
}

Future<void> addLocation(WidgetTester tester, String name, {String code = ''}) async {
  await tap(tester, 'location-add');
  await enter(tester, 'location-name', name);
  if (code.isNotEmpty) await enter(tester, 'location-code', code);
  await tap(tester, 'location-save');
}

Future<void> rename(WidgetTester tester, String id, String name) async {
  await tap(tester, 'location-$id');
  await enter(tester, 'location-name', name);
  await tap(tester, 'location-save');
}

/// One page back. `pageBack` finds the button by its English tooltip.
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).first);
  await tester.pumpAndSettle();
}

/// From anywhere in settings back to Home.
Future<void> backHome(WidgetTester tester) async {
  while (find.byKey(const ValueKey('home-business-name')).evaluate().isEmpty) {
    await goBack(tester);
  }
}

Future<void> openSyncScreen(WidgetTester tester) async {
  await openSettingsAnyLanguage(tester);
  await tap(tester, 'settings-sync');
}

void main() {
  testWidgets('criterion 1: added and renamed offline, shown at once, sent once when back online', (tester) async {
    final api = await pumpOwner(tester);
    api.sync.offline = true;
    await openLocations(tester);

    await addLocation(tester, 'Back store');
    expect(find.text('Back store'), findsOneWidget, reason: 'saved on the phone at once');
    expect(api.locationList, hasLength(1), reason: 'nothing reaches the server while offline');

    final added = tester.widget<ListTile>(find.ancestor(of: find.text('Back store'), matching: find.byType(ListTile)));
    final addedId = (added.key! as ValueKey<String>).value.replaceFirst('location-', '');
    await rename(tester, addedId, 'Bole store');
    expect(find.text('Bole store'), findsOneWidget);

    await backHome(tester);
    expect(find.text('2 changes waiting to be sent'), findsOneWidget);

    api.sync.offline = false;
    await tap(tester, 'sync-indicator');
    await tap(tester, 'sync-now');
    expect(find.text('All changes sent'), findsOneWidget);

    final writes = api.sync.writes;
    expect([for (final w in writes) '${w.method.name} ${w.path}'], [
      'post /businesses/b1/locations',
      'patch /businesses/b1/locations/$addedId',
    ]);
    expect(writes.last.headers['If-Match'], '"1"', reason: 'the rename is based on the version the create got');
    expect(api.locationList.last.name, 'Bole store');

    await backHome(tester);
    await openLocations(tester);
    expect(find.text('BA · Shop · Sells'), findsOneWidget, reason: 'the code the server chose');

    await backHome(tester);
    expect(find.byKey(const ValueKey('sync-indicator')), findsNothing);
  });

  testWidgets('a change made on another phone shows after the next sync', (tester) async {
    final api = await pumpOwner(tester);
    api.sync.changeElsewhere('l1', name: 'Merkato main');
    await openSyncScreen(tester);
    await tap(tester, 'sync-now');
    await goBack(tester);
    await tap(tester, 'settings-locations');
    expect(find.text('Merkato main'), findsOneWidget);
  });

  testWidgets('criterion 3: on a shared phone each change is sent in the name of who made it', (tester) async {
    final api = await pumpApp(
      tester,
      {...setUpPrefs('en'), ...setUpPrefs('en', userId: 'u2')},
      sessions: [signedIn, abebe],
      pins: {'u1': '1111', 'u2': '2222'},
      unlocked: 'u1',
    );
    api.sync.offline = true;
    await openLocations(tester);
    await addLocation(tester, 'Back store', code: 'BS');
    await backHome(tester);
    await tap(tester, 'home-lock');
    await tap(tester, 'lock-user-u2');
    await typePin(tester, '2222');

    await openLocations(tester);
    await rename(tester, 'l1', 'Merkato');
    await backHome(tester);

    api.sync.offline = false;
    await tap(tester, 'sync-indicator');
    await tap(tester, 'sync-now');
    expect({for (final w in api.sync.writes) w.method.name: w.headers['X-Actor-Id']}, {'post': 'u1', 'patch': 'u2'});
  });

  testWidgets('criterion 5: a stale edit takes the server version and tells the person', (tester) async {
    final api = await pumpOwner(tester);
    api.sync.changeElsewhere('l1', name: 'Merkato main');
    await openLocations(tester);
    await rename(tester, 'l1', 'Merkato');
    expect(api.sync.writes.single.headers['If-Match'], '1');
    expect(find.text('Merkato main was changed on another phone. Your change was not saved.'), findsOneWidget);
    expect(find.text('Merkato main'), findsOneWidget);
    expect(find.text('Merkato'), findsNothing);
  });

  testWidgets('a change the server refuses shows why; discarding asks first and undoes it', (tester) async {
    final api = await pumpOwner(tester);
    api.sync.writeError = (status: 403, code: 'permission_denied');
    await openLocations(tester);
    await addLocation(tester, 'Back store');
    expect(api.locationList, hasLength(1));

    await backHome(tester);
    expect(find.text('1 change needs your attention'), findsOneWidget);
    await tap(tester, 'sync-indicator');
    expect(textOf(tester, 'sync-state'), '1 change needs your attention', reason: 'not "0 changes waiting"');
    expect(find.text('Not accepted'), findsOneWidget);
    expect(find.text('Choose which stays'), findsNothing);
    expect(find.text('Add location Back store'), findsOneWidget);
    expect(find.textContaining("You don't have permission to do this."), findsOneWidget);
    expect(find.textContaining('Almaz'), findsOneWidget, reason: 'who made it');

    await tester.tap(find.textContaining('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Discard this change? It will not be sent, and it is undone on this phone.'), findsOneWidget);
    await tap(tester, 'sync-discard-confirm');
    expect(find.text('Add location Back store'), findsNothing);
    expect(find.text('All changes sent'), findsOneWidget);

    await backHome(tester);
    expect(find.byKey(const ValueKey('sync-indicator')), findsNothing);
    await openLocations(tester);
    expect(find.text('Back store'), findsNothing);
  });

  testWidgets('a refused change can be sent again', (tester) async {
    final api = await pumpOwner(tester);
    api.sync.writeError = (status: 422, code: 'location_code_taken');
    await openLocations(tester);
    await addLocation(tester, 'Back store', code: 'BS');
    await backHome(tester);
    await tap(tester, 'sync-indicator');
    expect(find.textContaining('Another location uses this code.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('All changes sent'), findsOneWidget);
    expect(api.locationList.last.name, 'Back store');
  });

  testWidgets('signing out with unsent work warns first, and cancelling keeps the person signed in', (tester) async {
    final api = await pumpOwner(tester);
    api.sync.offline = true;
    await openLocations(tester);
    await addLocation(tester, 'Back store');
    await goBack(tester);

    await tap(tester, 'sign-out');
    expect(
      find.text(
        "1 change made on this phone hasn't been sent yet. If you continue, it will still be sent when someone from Almaz Trading signs in.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sign-out')), findsOneWidget, reason: 'still signed in');

    await tap(tester, 'sign-out');
    await tap(tester, 'unsent-continue');
    expect(find.text('Enter your email or phone number'), findsOneWidget);
  });

  testWidgets('the business switcher shows how many changes each business has waiting', (tester) async {
    final api = await pumpOwner(tester, api: FakeApi()..mine = const MyBusinesses(businesses: [shop, kiosk], invitations: []));
    api.sync.offline = true;
    await openLocations(tester);
    await addLocation(tester, 'Back store');
    await backHome(tester);
    await tap(tester, 'home-switch-business');
    expect(find.text('1 not sent'), findsOneWidget);
    expect(find.byKey(const ValueKey('unsent-b2')), findsNothing);
  });

  testWidgets('criterion 6: when what the phone may see changes, locations no longer sent are removed', (tester) async {
    final db = memoryDatabase();
    const gone = Location(id: 'l9', kind: LocationKind.shop, name: 'Old shop', code: 'OS', canSell: true, active: true, version: 1);
    await tester.runAsync(() async {
      await IdentityCache(db).saveBusinesses('u1', [shop]);
      await pullLocations(db, shop.id, [mainShop, gone]);
    });
    final api = await pumpOwner(tester, db: db);
    await openLocations(tester);
    expect(find.text('Old shop'), findsOneWidget, reason: 'a pull adds and changes, it removes nothing');

    // Someone on this phone lost the location: the server answers 410.
    api.sync.expireCursor = true;
    await goBack(tester);
    await tap(tester, 'settings-sync');
    await tap(tester, 'sync-now');
    await goBack(tester);
    await tap(tester, 'settings-locations');
    expect(find.text('Merkato shop'), findsOneWidget);
    expect(find.text('Old shop'), findsNothing);
  });

  testWidgets("criterion 8: a removed phone wipes that business's unsent work, and nothing of another's", (tester) async {
    final db = memoryDatabase();
    late DriftSyncStorage storage;
    await tester.runAsync(() async {
      await IdentityCache(db).saveBusinesses('u1', [shop, kiosk]);
      storage = DriftSyncStorage(db);
      await storage.initialize();
      final queue = OperationQueue(storage: storage);
      for (final business in [shop.id, kiosk.id]) {
        await queue.enqueue(
          SyncMutation.update(entity: 'locations', id: 'l1', data: {'name': 'Queued', '_actor': 'u1'}),
          accountId: business,
        );
      }
    });
    final api = FakeApi()
      ..accessError = const ApiException(403, 'device_revoked', '')
      ..mine = const MyBusinesses(businesses: [kiosk], invitations: []);
    api.sync.revoked.add(shop.id);
    await pumpOwner(tester, api: api, db: db);
    expect(find.text('This phone was removed from Almaz Trading.'), findsOneWidget);

    late Map<SyncOperationStatus, int> wiped, kept;
    await tester.runAsync(() async {
      wiped = await storage.countOperations(accountId: shop.id);
      kept = await storage.countOperations(accountId: kiosk.id);
    });
    expect(wiped, isEmpty);
    expect(kept, {SyncOperationStatus.pending: 1});
  });

  for (final language in ['am', 'om', 'en']) {
    testWidgets('criterion 9 [$language]: the indicator and the sync screen in the person\'s language', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      final api = await pumpOwner(tester, language: language);
      api.sync.offline = true;
      await openLocations(tester);
      await addLocation(tester, 'Back store');
      await backHome(tester);
      expect(find.text(l10n.syncWaiting(1)), findsOneWidget);

      await tap(tester, 'sync-indicator');
      expect(find.text(l10n.syncTitle), findsOneWidget);
      expect(find.text(l10n.syncAddLocation('Back store')), findsOneWidget);
      expect(find.text(l10n.syncWaitingTitle), findsOneWidget);

      api.sync.offline = false;
      await tap(tester, 'sync-now');
      expect(find.text(l10n.syncStateSynced), findsOneWidget);
      expect(find.textContaining(l10n.syncLastSynced('').trim()), findsOneWidget);
    });
  }
}
