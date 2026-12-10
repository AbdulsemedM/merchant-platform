import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';

import 'test_app.dart';

const trading = BusinessSummary(id: 'b1', name: 'Almaz Trading', phone: '+251911000000');
const kiosk = BusinessSummary(id: 'b2', name: 'Piassa Kiosk');

const access = BusinessAccess(
  membershipId: 'm1',
  businessWideRole: null,
  permissionsByLocation: {
    'l1': {'sales.create', 'stock.view'},
  },
  deviceCode: 'D03',
);

const warehouse = Location(id: 'l2', kind: LocationKind.warehouse, name: 'Store', code: 'ST', canSell: false, active: true, version: 2);

void main() {
  late AppDatabase db;
  late IdentityCache cache;

  setUp(() {
    db = memoryDatabase();
    cache = IdentityCache(db);
  });
  tearDown(() => db.close());

  test('businesses come back per person, in the order saved', () async {
    await cache.saveBusinesses('u1', [kiosk, trading]);
    await cache.saveBusinesses('u2', [trading]);
    expect((await cache.businesses('u1')).map((b) => b.id), ['b2', 'b1']);
    expect((await cache.businesses('u2')).single.phone, '+251911000000');
    expect(await cache.businesses('u3'), isEmpty);
  });

  test('saving the list again replaces it, and drops businesses nobody here belongs to', () async {
    await cache.saveBusinesses('u1', [trading, kiosk]);
    await pullLocations(db, kiosk.id, [warehouse]);
    await cache.saveBusinesses('u1', [trading]);
    expect((await cache.businesses('u1')).map((b) => b.id), ['b1']);
    expect(await cache.locations('b2'), isEmpty, reason: "the dropped business's locations go with it");
  });

  test('access round-trips, and saving it adds a business the list has not seen yet', () async {
    await cache.saveAccess('u1', trading, access);
    final read = (await cache.access('u1', 'b1'))!;
    expect(read.deviceCode, 'D03');
    expect(read.can('sales.create', 'l1'), isTrue);
    expect(read.can('prices.change', 'l1'), isFalse);
    expect(await cache.access('u2', 'b1'), isNull, reason: 'access is per person');
    expect((await cache.businesses('u1')).single.name, 'Almaz Trading');
  });

  test('pulled locations keep the order they arrived in; later changes update them in place', () async {
    await cache.saveBusinesses('u1', [trading]);
    await pullLocations(db, trading.id, [mainShop, warehouse]);
    const renamed = Location(id: 'l2', kind: LocationKind.warehouse, name: 'Back store', code: 'ST', canSell: false, active: true, version: 3);
    await pullLocations(db, trading.id, [renamed]);
    expect((await cache.locations('b1')).map((l) => l.id), ['l1', 'l2']);
    final store = (await cache.locations('b1')).last;
    expect((store.name, store.kind, store.canSell, store.version), ('Back store', LocationKind.warehouse, false, 3));
  });

  test('a pulled location of a business nobody here belongs to is not kept', () async {
    await pullLocations(db, kiosk.id, [warehouse]);
    expect(await cache.locations('b2'), isEmpty);
  });

  test('peopleIn lists who on this phone belongs to a business', () async {
    await cache.saveBusinesses('u1', [trading, kiosk]);
    await cache.saveBusinesses('u2', [trading]);
    expect(await cache.peopleIn('b1'), ['u1', 'u2']);
    expect(await cache.peopleIn('b2'), ['u1']);
  });

  test("a person's access removed: their rows go; the business stays for others on the phone", () async {
    await cache.saveBusinesses('u1', [trading]);
    await cache.saveBusinesses('u2', [trading]);
    await cache.saveAccess('u1', trading, access);
    await cache.saveAccess('u2', trading, access);
    await pullLocations(db, trading.id, [mainShop]);

    await cache.removeMembership('u1', 'b1');
    expect(await cache.businesses('u1'), isEmpty);
    expect(await cache.access('u1', 'b1'), isNull);
    expect(await cache.access('u2', 'b1'), isNotNull);
    expect(await cache.locations('b1'), hasLength(1));

    await cache.removeMembership('u2', 'b1');
    expect(await cache.locations('b1'), isEmpty, reason: 'nobody here belongs to it any more');
  });

  test('forgetting a person removes only what nobody else on the phone needs', () async {
    await cache.saveBusinesses('u1', [trading, kiosk]);
    await cache.saveBusinesses('u2', [trading]);
    await pullLocations(db, kiosk.id, [warehouse]);
    await cache.saveAccess('u1', trading, access);

    await cache.forgetUser('u1');
    expect(await cache.access('u1', 'b1'), isNull);
    expect(await cache.locations('b2'), isEmpty);
    expect((await cache.businesses('u2')).single.id, 'b1');
  });

  test('a revoked phone wipes the business for everyone', () async {
    await cache.saveBusinesses('u1', [trading, kiosk]);
    await cache.saveBusinesses('u2', [trading]);
    await cache.saveAccess('u2', trading, access);
    await pullLocations(db, trading.id, [mainShop]);

    await cache.wipeBusiness('b1');
    expect((await cache.businesses('u1')).map((b) => b.id), ['b2']);
    expect(await cache.businesses('u2'), isEmpty);
    expect(await cache.access('u2', 'b1'), isNull);
    expect(await cache.locations('b1'), isEmpty);
  });
}
