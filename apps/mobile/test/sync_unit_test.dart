import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_client.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/session_store.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';
import 'package:stock_mobile/core/sync/business_transport.dart';
import 'package:stock_mobile/core/sync/carrier.dart';
import 'package:stock_mobile/core/sync/classifier.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/core/sync/location_writes.dart';
import 'package:synclane/synclane.dart';
import 'package:synclane_drift/synclane_drift.dart';
import 'package:synclane_test/synclane_test.dart';

import 'test_app.dart';

void main() {
  group('BusinessTransport', () {
    test(
      "puts the request under its business and the actor in X-Actor-Id; keeps the phone's own keys",
      () async {
        final inner = FakeSyncTransport();
        await BusinessTransport(inner).send(
          SyncRequest(
            method: SyncHttpMethod.patch,
            path: '/locations/l1',
            accountId: 'b1',
            headers: const {'If-Match': '3'},
            body: const {
              'name': 'Merkato',
              actorKey: 'u2',
              beforeKey: {'name': 'Merkato shop'},
            },
          ),
        );
        final sent = inner.requests.single;
        expect(sent.path, '/businesses/b1/locations/l1');
        expect(sent.headers, {'If-Match': '3', 'X-Actor-Id': 'u2'});
        expect(sent.body, {'name': 'Merkato'});
      },
    );

    test('a request with no actor goes as the carrier', () async {
      final inner = FakeSyncTransport();
      await BusinessTransport(inner).send(
        SyncRequest(
          method: SyncHttpMethod.get,
          path: '/sync/locations/changes',
          accountId: 'b1',
        ),
      );
      expect(inner.requests.single.headers.containsKey('X-Actor-Id'), isFalse);
    });
  });

  group('ApiResponseClassifier', () {
    DeliveryOutcome classify(int status, Object? body) =>
        const ApiResponseClassifier().classifyResponse(
          SyncResponse(statusCode: status, body: body),
          operationId: 'op',
          now: DateTime.utc(2026, 12, 10),
        );

    test("keeps the API's error code, never its message", () {
      final outcome = classify(403, {
        'code': 'permission_denied',
        'message': 'Almaz may not',
        'details': {},
      });
      final error = (outcome as DeliveryRejected).error;
      expect(apiErrorCode(error), 'permission_denied');
      expect(error.message, isNot(contains('Almaz')));
    });

    test(
      'a conflict stays a conflict; a body without a code keeps the default',
      () {
        expect(
          classify(412, {'code': 'version_conflict', 'details': {}}),
          isA<DeliveryConflicted>(),
        );
        expect(
          apiErrorCode((classify(422, 'nope') as DeliveryRejected).error),
          isNull,
        );
      },
    );
  });

  group('remoteStateFromApi', () {
    test('a conflict: the current state from details', () {
      final state = remoteStateFromApi(
        SyncResponse(
          statusCode: 412,
          body: {
            'code': 'version_conflict',
            'details': {
              'current': {'id': 'l1', 'name': 'Merkato main', 'version': 4},
            },
          },
        ),
      );
      expect(state.data?['name'], 'Merkato main');
      expect(state.version, '4');
    });

    test('a successful write: the returned location and its ETag', () {
      final state = remoteStateFromApi(
        SyncResponse(
          statusCode: 200,
          headers: {'etag': '"5"'},
          body: {'id': 'l1', 'version': 5},
          serverVersion: '"5"',
        ),
      );
      expect(state.version, '"5"');
      expect(parseVersion(state.version), 5);
    });
  });

  group('SyncCarrier', () {
    late AppDatabase db;
    late IdentityCache cache;
    late ApiClient api;
    String? active;

    Session session(String id) => Session(
      tokens: Tokens(accessToken: 'token-$id', refreshToken: 'r-$id'),
      user: UserProfile(id: id, email: '$id@example.com', language: 'en'),
    );

    setUp(() async {
      db = memoryDatabase();
      cache = IdentityCache(db);
      api = ApiClient(baseUrl: 'http://fake', store: InMemorySessionStore());
      active = null;
      await cache.saveBusinesses('u1', [shop]);
      await cache.saveBusinesses('u2', [shop]);
    });
    tearDown(() => db.close());

    SyncCarrier carrier() =>
        SyncCarrier(api: api, cache: cache, activeUserId: () => active);

    test(
      'the person using the app carries the requests when they belong to the business',
      () async {
        api
          ..remember(session('u1'))
          ..remember(session('u2'));
        active = 'u2';
        expect(await carrier().accessToken('b1'), 'token-u2');
      },
    );

    test(
      'while locked, or when that person signed out, another member signed in here carries them',
      () async {
        api.remember(session('u2'));
        expect(await carrier().accessToken('b1'), 'token-u2');
        active = 'u1';
        expect(
          await carrier().carrierFor('b1'),
          'u2',
          reason: 'u1 has no session on this phone',
        );
      },
    );

    test(
      'nobody in the business signed in here: no token, so the business waits',
      () async {
        api.remember(session('u3'));
        active = 'u3';
        expect(await carrier().accessToken('b1'), isNull);
      },
    );
  });

  group('locations on the phone', () {
    late AppDatabase db;
    late DriftSyncStorage storage;
    late LocationWrites writes;

    setUp(() async {
      db = memoryDatabase();
      await IdentityCache(db).saveBusinesses('u1', [shop]);
      storage = DriftSyncStorage(db);
      await storage.initialize();
      writes = LocationWrites(db, OperationQueue(storage: storage));
    });
    tearDown(() => db.close());

    test(
      'a full resync removes what the server no longer sends, but never a location not sent yet',
      () async {
        const old = Location(
          id: 'l9',
          kind: LocationKind.shop,
          name: 'Old shop',
          code: 'OS',
          canSell: true,
          active: true,
          version: 1,
        );
        await pullLocations(db, shop.id, [mainShop, old]);
        await writes.create(
          shop.id,
          actorId: 'u1',
          id: 'l10',
          kind: LocationKind.warehouse,
          name: 'New store',
          canSell: false,
        );

        final adapter = LocationsAdapter(db);
        await adapter.prepareFullResyncFor(shop.id);
        await pullLocations(db, shop.id, [mainShop]);
        await adapter.completeFullResyncFor(shop.id);

        expect(
          [for (final l in await IdentityCache(db).locations(shop.id)) l.id],
          ['l1', 'l10'],
        );
      },
    );

    test('a write and its queued change commit together', () async {
      await pullLocations(db, shop.id, [mainShop]);
      await expectLater(
        writes.update(shop.id, 'missing', actorId: 'u1', name: 'X'),
        throwsA(isA<StateError>()),
      );
      expect(await storage.countOperations(accountId: shop.id), isEmpty);

      await writes.update(shop.id, 'l1', actorId: 'u1', name: 'Merkato');
      final queued = await storage.listOperations(
        accountId: shop.id,
        limit: 10,
      );
      expect(queued.single.payload, {
        'name': 'Merkato',
        actorKey: 'u1',
        beforeKey: {'name': 'Merkato shop'},
      });
      expect(queued.single.baseVersion, '1');
      expect(
        (await IdentityCache(db).locations(shop.id)).single.name,
        'Merkato',
      );
    });

    test('nothing changed: nothing is queued', () async {
      await pullLocations(db, shop.id, [mainShop]);
      await writes.update(
        shop.id,
        'l1',
        actorId: 'u1',
        name: 'Merkato shop',
        active: true,
      );
      expect(await storage.countOperations(accountId: shop.id), isEmpty);
    });

    test('discarding a change puts back what it replaced', () async {
      await pullLocations(db, shop.id, [mainShop]);
      await writes.update(
        shop.id,
        'l1',
        actorId: 'u1',
        name: 'Merkato',
        active: false,
      );
      final queued = (await storage.listOperations(
        accountId: shop.id,
        limit: 10,
      )).single;
      await writes.undo(queued);
      final l = (await IdentityCache(db).locations(shop.id)).single;
      expect((l.name, l.active), ('Merkato shop', true));
    });
  });
}
