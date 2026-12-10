import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';

import 'test_app.dart';

const kiosk = BusinessSummary(id: 'b2', name: 'Piassa Kiosk');

/// Almaz unlocked on home in [shop], with [api] and the database [db].
Future<void> pumpAlmaz(WidgetTester tester, FakeApi api, IdentityCacheHarness h) => pumpApp(
  tester,
  setUpPrefs('en'),
  session: signedIn,
  pins: {'u1': '1111'},
  unlocked: 'u1',
  api: api,
  db: h.db,
);

/// A database the test can fill and inspect around the app.
class IdentityCacheHarness {
  final db = memoryDatabase();
  late final cache = IdentityCache(db);

  /// Fills the cache as a session online would have. Real I/O must leave the fake clock.
  Future<void> run(WidgetTester tester, Future<void> Function(IdentityCache cache) body) async =>
      tester.runAsync(() => body(cache));
}

void main() {
  testWidgets('opening a business online saves access, and sync saves its locations, for later', (tester) async {
    final h = IdentityCacheHarness();
    final api = FakeApi();
    await pumpAlmaz(tester, api, h);

    late BusinessAccess? access;
    late List<Location> locations;
    await h.run(tester, (cache) async {
      access = await cache.access('u1', 'b1');
      locations = await cache.locations('b1');
    });
    expect(access?.isOwner, isTrue);
    expect(locations.single.name, 'Merkato shop');
  });

  testWidgets('offline, permissions come from the cache: the owner still sees administration', (tester) async {
    final h = IdentityCacheHarness();
    await h.run(tester, (cache) => cache.saveAccess('u1', shop, ownerAccess));
    final api = FakeApi()..offline = true;
    await pumpAlmaz(tester, api, h);

    await openSettings(tester);
    await scrollTo(tester, 'settings-locations');
    expect(find.byKey(const ValueKey('settings-locations')), findsOneWidget);
  });

  testWidgets('offline, the locations list shows the saved copy', (tester) async {
    final h = IdentityCacheHarness();
    await h.run(tester, (cache) async {
      await cache.saveAccess('u1', shop, ownerAccess);
      await pullLocations(h.db, shop.id, [mainShop]);
    });
    final api = FakeApi()..offline = true;
    await pumpAlmaz(tester, api, h);
    await openSettings(tester);
    await tap(tester, 'settings-locations');
    expect(find.text('Merkato shop'), findsOneWidget);
  });

  testWidgets('offline, the business switcher lists the businesses saved last time', (tester) async {
    final h = IdentityCacheHarness();
    await h.run(tester, (cache) => cache.saveBusinesses('u1', [shop, kiosk]));
    final api = FakeApi()..offline = true;
    await pumpAlmaz(tester, api, h);

    await tap(tester, 'home-switch-business');
    expect(find.byKey(const ValueKey('switch-to-b2')), findsOneWidget);
    await tap(tester, 'switch-to-b2');
    expect(find.text('Piassa Kiosk'), findsOneWidget);
  });

  testWidgets('a removed phone wipes the business from the cache for everyone', (tester) async {
    final h = IdentityCacheHarness();
    await h.run(tester, (cache) async {
      await cache.saveBusinesses('u1', [shop, kiosk]);
      await cache.saveBusinesses('u2', [shop]);
      await pullLocations(h.db, shop.id, [mainShop]);
    });
    final api = FakeApi()
      ..accessError = const ApiException(403, 'device_revoked', '')
      ..mine = const MyBusinesses(businesses: [kiosk], invitations: []);
    await pumpAlmaz(tester, api, h);
    expect(find.text('This phone was removed from Almaz Trading.'), findsOneWidget);

    late List<String> mine, theirs;
    late List<Location> locations;
    await h.run(tester, (cache) async {
      mine = [for (final b in await cache.businesses('u1')) b.id];
      theirs = [for (final b in await cache.businesses('u2')) b.id];
      locations = await cache.locations('b1');
    });
    expect(mine, ['b2']);
    expect(theirs, isEmpty);
    expect(locations, isEmpty);
  });

  testWidgets("access removed for one person keeps the business for others on the phone", (tester) async {
    final h = IdentityCacheHarness();
    await h.run(tester, (cache) async {
      await cache.saveBusinesses('u1', [shop]);
      await cache.saveBusinesses('u2', [shop]);
    });
    final api = FakeApi()..accessError = const ApiException(403, 'access_removed', '');
    await pumpAlmaz(tester, api, h);
    expect(find.text('Your access to Almaz Trading was removed.'), findsOneWidget);

    late List<String> mine, theirs;
    await h.run(tester, (cache) async {
      mine = [for (final b in await cache.businesses('u1')) b.id];
      theirs = [for (final b in await cache.businesses('u2')) b.id];
    });
    expect(mine, isEmpty);
    expect(theirs, ['b1']);
  });

  testWidgets('signing out removes that person from the cache', (tester) async {
    final h = IdentityCacheHarness();
    final api = FakeApi();
    await pumpAlmaz(tester, api, h);
    await openSettings(tester);
    await tap(tester, 'sign-out');

    late BusinessAccess? access;
    await h.run(tester, (cache) async => access = await cache.access('u1', 'b1'));
    expect(access, isNull);
  });
}
