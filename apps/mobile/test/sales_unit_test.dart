import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/catalog/price_id.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';
import 'package:stock_mobile/core/sales/cart.dart';
import 'package:stock_mobile/core/sales/sales.dart';
import 'package:stock_mobile/core/stock/stock.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/core/sync/sale_writes.dart';
import 'package:stock_mobile/core/sync/sync_service.dart';
import 'package:synclane/synclane.dart';

import 'test_app.dart';

// Slice 5 spec §4 and §8: the cart, and what completing a sale or a return
// saves and sends.

const shopLocation = Location(id: 'l1', kind: LocationKind.shop, name: 'Merkato shop', code: 'ME', canSell: true, active: true, version: 1);
const bottle = ProductUnit(id: 'p1-bottle', key: 'bottle', factorMilli: 1000, isBase: true);
const carton = ProductUnit(id: 'p1-carton', key: 'carton', factorMilli: 12000, isBase: false, sort: 1);
const oil = Product(id: 'p1', name: 'ዘይት 1 ሊትር', version: 1, units: [bottle, carton]);
const vat = Tax(name: 'VAT', rateBp: 1500, included: true);
final at = DateTime.utc(2026, 12, 24, 9);

class Phone {
  Phone(this.db, this.api) : sync = SyncService(db: db, transport: api.sync, activeBusiness: () => 'b1');

  final AppDatabase db;
  final FakeApi api;
  final SyncService sync;
  late final sales = SalesStore(db);
  late final catalog = CatalogStore(db);
  late final carts = CartStore(db, catalog);

  Future<int> stock() async => (await StockStore(db, catalog).watchLine('b1', 'l1', 'p1').first)!.quantityMilli;
  Future<int> unsent() => sync.unsent('b1');

  Future<String> sell(
    String id, {
    List<SaleDraftLine>? lines,
    int discountSantim = 0,
    Tax? tax,
    int? paidSantim,
    int tenderedSantim = 200000,
    String? cartId,
    DateTime? occurredAt,
    Location location = shopLocation,
  }) => sync.sales.complete(
    'b1',
    id: id,
    actorId: 'u1',
    actorName: 'Almaz',
    location: location,
    deviceCode: 'D01',
    priceLevelId: 'pl-retail',
    tax: tax,
    lines: lines ?? [line('$id-1')],
    discountSantim: discountSantim,
    payments: [Payment(id: '$id-pay', method: 'cash', amountSantim: paidSantim ?? 9500, tenderedSantim: tenderedSantim)],
    occurredAt: occurredAt ?? at,
    cartId: cartId,
  );

  Future<String> giveBack(String id, Sale sale, List<ReturnDraftLine> lines, int santim) => sync.sales.giveBack(
    'b1',
    id: id,
    actorId: 'u1',
    sale: sale,
    location: shopLocation,
    deviceCode: 'D01',
    lines: lines,
    reason: 'Broken',
    payments: [Payment(id: '$id-pay', method: 'cash', amountSantim: santim)],
    occurredAt: at,
  );
}

SaleDraftLine line(String id, {ProductUnit unit = bottle, int quantityMilli = 1000, int priceSantim = 9500, int taxRateBp = 0}) => (
  id: id,
  product: oil,
  unit: unit,
  quantityMilli: quantityMilli,
  listPriceSantim: priceSantim,
  priceSantim: priceSantim,
  priceReason: null,
  taxRateBp: taxRateBp,
);

/// A phone with the shop and 100 bottles of oil, synced.
Future<Phone> phone() async {
  final db = memoryDatabase();
  final api = FakeApi();
  final p = Phone(db, api);
  addTearDown(() async {
    await p.sync.dispose();
    await db.close();
  });
  await IdentityCache(db).saveAccess('u1', shop, ownerAccess);
  api.sync.catalog[SyncedEntity.products]!['p1'] = {
    'id': 'p1',
    'name': oil.name,
    'categoryId': null,
    'code': null,
    'taxExempt': false,
    'archived': false,
    'lowStockMilli': null,
    'version': 1,
    'units': [for (final u in oil.units) u.toJson()],
  };
  api.sync.moveElsewhere('l1', 'p1', 100000);
  await p.sync.ready;
  await p.sync.syncNow();
  return p;
}

void main() {
  group('completing a sale', () {
    test('saves the sale, takes the stock at once, counts up, empties the cart and queues one command', () async {
      final p = await phone();
      await p.carts.add('b1', locationId: 'l1', userId: 'u1', priceLevelId: 'pl-retail', product: oil, unit: bottle, setPriceSantim: 9500);
      final cart = (await p.carts.cart('l1', 'u1'))!;
      final number = await p.sell(
        's1',
        cartId: cart.id,
        lines: [line('a', unit: carton, priceSantim: 108000, taxRateBp: 1500), line('b', quantityMilli: 3000, taxRateBp: 1500)],
        discountSantim: 500,
        tax: vat,
        paidSantim: 136000,
      );
      expect(number, 'ME-D01-000001');
      expect(await p.stock(), 85000);
      expect(await p.carts.cart('l1', 'u1'), isNull);
      expect(await p.unsent(), 1);

      final sale = (await p.sales.sale('s1'))!;
      expect(sale.status, SaleStatus.pending);
      expect((sale.totalSantim, sale.discountSantim, sale.amountSantim, sale.taxName), (136000, 500, 136500, 'VAT'));
      expect(sale.lines.map((l) => l.amounts.totalSantim).reduce((a, b) => a + b), 136000);
      expect(sale.payments.single.changeSantim, 200000 - 136000);

      await p.sync.syncNow();
      expect(await p.unsent(), 0);
      expect(p.api.sync.sales.keys, ['s1']);
      expect(p.api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', 85000));
      expect(await p.stock(), 85000, reason: 'the pulled balance and the movements are not added twice');
      expect((await p.sales.sale('s1'))!.status, SaleStatus.recorded);
      expect(await p.sell('s2'), 'ME-D01-000002');
    });

    test('completing the same sale again changes nothing (criterion 4)', () async {
      final p = await phone();
      final numbers = await Future.wait([p.sell('s1'), p.sell('s1')]);
      expect(numbers, ['ME-D01-000001', 'ME-D01-000001']);
      expect(await p.stock(), 99000);
      expect(await p.unsent(), 1);
    });

    test('a failure in the middle leaves nothing of it (criterion 4)', () async {
      final p = await phone();
      await p.sell('s1');
      // The second line's id is taken: it fails after the sale, its number and a movement were written.
      await expectLater(p.sell('s2', lines: [line('new'), line('s1-1')], paidSantim: 19000), throwsA(anything));
      await expectLater(p.sell('s3', paidSantim: 9499), throwsArgumentError);
      await expectLater(p.sell('s3', tenderedSantim: 9499), throwsArgumentError);
      expect(await p.sales.sale('s2'), isNull);
      expect(await p.stock(), 99000);
      expect(await p.unsent(), 1);
      expect(await p.sell('s4'), 'ME-D01-000002', reason: 'no number was used up');
    });

    test('numbers go on from the last one the server knows, and never back (criterion 6)', () async {
      final p = await phone();
      BusinessAccess access(int last) => BusinessAccess(
        membershipId: 'm1',
        businessWideRole: 'owner',
        permissionsByLocation: const {},
        deviceCode: 'D01',
        lastNumber: last,
      );
      final cache = IdentityCache(p.db);
      await cache.saveAccess('u1', shop, access(41));
      expect(await p.sell('s1'), 'ME-D01-000042');
      await cache.saveAccess('u1', shop, access(41));
      expect(await p.sell('s2'), 'ME-D01-000043');

      // Everyone signs out: the business's rows go, its counter stays.
      await cache.forgetUser('u1');
      expect(await p.db.select(p.db.localSales).get(), isEmpty);
      await cache.saveAccess('u1', shop, access(41));
      expect(await p.sell('s3'), 'ME-D01-000044');
    });

    test('a location without a code yet can’t number a sale', () async {
      final p = await phone();
      const unsent = Location(id: 'l1', kind: LocationKind.shop, name: 'Bole', code: '', canSell: true, active: true, version: 0);
      await expectLater(p.sell('s1', location: unsent), throwsStateError);
      expect(await p.unsent(), 0);
    });
  });

  group('the server’s answers', () {
    test('a sale held for the owner gives the stock back and says so (criterion 7)', () async {
      final p = await phone();
      await p.sell('s1');
      p.api.sync.quarantineSales = true;
      await p.sync.syncNow();
      expect(await p.stock(), 100000);
      expect((await p.sales.sale('s1'))!.status, SaleStatus.quarantined);
    });

    test('a sale waits for a product added offline, and fails with it', () async {
      final p = await phone();
      p.api.sync.catalog[SyncedEntity.products]!.remove('p1');
      await p.sync.queue.enqueue(SyncMutation.create(entity: SyncedEntity.products, id: 'p1', data: {'id': 'p1', 'name': 'ዘይት'}), accountId: 'b1');
      await p.sell('s1');
      p.api.sync.writeError = (status: 422, code: 'duplicate_unit');
      await p.sync.syncNow();
      expect([for (final w in p.api.sync.writes) w.path], ['/businesses/b1/products'], reason: 'the sale was not sent without its product');

      final failed = (await p.sync.waiting('b1')).firstWhere((o) => o.entityName == SyncedEntity.sales);
      expect(failed.status, SyncOperationStatus.rejected);
      await p.sync.discard(failed);
      expect(await p.sales.sale('s1'), isNull);
      expect(await p.stock(), 100000);
    });

    test('the phone’s own keys stay on the phone, and the seller is named', () async {
      final p = await phone();
      await p.sell('s1');
      await p.sync.syncNow();
      final sent = p.api.sync.writes.single;
      expect((sent.body! as Map).keys.where((k) => (k as String).startsWith('_')), isEmpty);
      expect(sent.headers['X-Actor-Id'], 'u1');
    });
  });

  group('returns', () {
    test('three parts give back exactly what was paid; goods that are broken stay out of stock (criterion 9)', () async {
      final p = await phone();
      await p.sell('s1', lines: [line('a', quantityMilli: 3000)], discountSantim: 18500, paidSantim: 10000);
      var given = 0;
      for (final (i, santim) in [3333, 3333, 3334].indexed) {
        final sale = (await p.sales.sale('s1'))!;
        await p.giveBack('r$i', sale, [(id: 'r$i-a', line: sale.lines.single, quantityMilli: 1000, restock: i < 2)], santim);
        given += santim;
      }
      expect(given, 10000);
      expect(await p.stock(), 99000);
      final sale = (await p.sales.sale('s1'))!;
      expect(sale.returnedSantim, 10000);
      expect(sale.returnedOf('a').quantityMilli, 3000);
      expect([for (final r in sale.returns) r.number], ['ME-D01-000002', 'ME-D01-000003', 'ME-D01-000004']);
      await expectLater(
        p.giveBack('r9', sale, [(id: 'r9-a', line: sale.lines.single, quantityMilli: 1000, restock: true)], 0),
        throwsArgumentError,
      );

      await p.sync.syncNow();
      expect(p.api.sync.writes.map((w) => w.path.split('/').last), ['sales', 'sale-returns', 'sale-returns', 'sale-returns']);
      expect(p.api.sync.stockBalances['l1/p1'], containsPair('quantityMilli', 99000));
      expect(await p.stock(), 99000);
      expect((await p.sales.sale('s1'))!.returns.map((r) => r.status).toSet(), {SaleStatus.recorded});
    });

    test('a return waits for its sale, and is refused with it', () async {
      final p = await phone();
      await p.sell('s1');
      final sale = (await p.sales.sale('s1'))!;
      await p.giveBack('r1', sale, [(id: 'r1-a', line: sale.lines.single, quantityMilli: 1000, restock: true)], 9500);
      p.api.sync.writeError = (status: 422, code: 'sale_math');
      await p.sync.syncNow();
      expect(p.api.sync.writes, hasLength(1));
      final waiting = await p.sync.waiting('b1');
      expect([for (final o in waiting) o.status], [SyncOperationStatus.rejected, SyncOperationStatus.rejected]);

      // Discarding the sale takes its return along: there is nothing left to give back.
      await p.sync.discard(waiting.firstWhere((o) => o.entityName == SyncedEntity.sales));
      expect(await p.unsent(), 0);
      expect(await p.stock(), 100000);
      expect(await p.db.select(p.db.localReturns).get(), isEmpty);
    });

    test('discarding only the return keeps the sale', () async {
      final p = await phone();
      await p.sell('s1');
      await p.sync.syncNow();
      final sale = (await p.sales.sale('s1'))!;
      await p.giveBack('r1', sale, [(id: 'r1-a', line: sale.lines.single, quantityMilli: 1000, restock: true)], 9500);
      expect(await p.stock(), 100000);
      await p.sync.discard((await p.sync.waiting('b1')).single);
      expect(await p.stock(), 99000);
      expect((await p.sales.sale('s1'))!.returns, isEmpty);
    });
  });

  test('the list shows this phone’s sales with what was given back; old ones go once they are sent', () async {
    final p = await phone();
    await p.sell('old', occurredAt: DateTime.utc(2026, 11, 1));
    await p.sync.syncNow();
    await p.sell('unsent', occurredAt: DateTime.utc(2026, 11, 2));
    await p.sell('new');
    final sale = (await p.sales.sale('new'))!;
    await p.giveBack('r1', sale, [(id: 'r1-a', line: sale.lines.single, quantityMilli: 500, restock: true)], 4750);

    Future<List<String>> ids({DateTime? from, String number = '', String? actorId}) async =>
        [for (final s in await p.sales.watchSales('b1', 'l1', from: from, number: number, actorId: actorId).first) s.id];
    expect(await ids(), ['new', 'unsent', 'old']);
    expect((await p.sales.watchSales('b1', 'l1').first).first.returnedSantim, 4750);
    expect(await p.sales.watchSoldSince('b1', at).first, 9500 - 4750);
    expect(await p.sales.watchSoldSince('b1', at, actorId: 'u2').first, 0);
    expect(await ids(from: DateTime.utc(2026, 12, 24)), ['new']);
    expect(await ids(number: 'd01-000002'), ['unsent']);
    expect(await ids(actorId: 'u2'), isEmpty);

    await p.sales.forgetBefore(DateTime.utc(2026, 12, 1));
    expect(await ids(), ['new', 'unsent']);
  });

  group('the cart', () {
    Future<void> add(Phone p, {ProductUnit unit = bottle, int? set = 9500, int? typed, String user = 'u1'}) => p.carts.add(
      'b1',
      locationId: 'l1',
      userId: user,
      priceLevelId: 'pl-retail',
      product: oil,
      unit: unit,
      setPriceSantim: set,
      typedPriceSantim: typed,
    );
    PriceBook prices(int? bottleSantim) => PriceBook({
      priceId('p1-bottle', 'pl-retail', null): Price(
        id: priceId('p1-bottle', 'pl-retail', null),
        productUnitId: 'p1-bottle',
        priceLevelId: 'pl-retail',
        priceSantim: bottleSantim,
        version: 1,
      ),
    });
    Future<PricedCart> priced(Phone p, int? bottleSantim, {Tax? tax}) async =>
        priceCart((await p.carts.cart('l1', 'u1'))!, prices: prices(bottleSantim), tax: tax, locationId: 'l1');

    test('is one per person and location; adding again adds to the line', () async {
      final p = await phone();
      await add(p);
      await add(p);
      await add(p, unit: carton, set: null, typed: 100000);
      await add(p, user: 'u2');
      final cart = (await p.carts.cart('l1', 'u1'))!;
      expect([for (final l in cart.lines) (l.unit.key, l.quantityMilli)], [('bottle', 2000), ('carton', 1000)]);
      expect((await p.carts.cart('l1', 'u2'))!.lines, hasLength(1));
      expect(await p.carts.cart('l2', 'u1'), isNull);

      // Leaving the phone takes the person's cart along.
      await IdentityCache(p.db).saveAccess('u2', shop, ownerAccess);
      await IdentityCache(p.db).forgetUser('u1');
      expect(await p.carts.cart('l1', 'u1'), isNull);
      expect(await p.carts.cart('l1', 'u2'), isNotNull);
    });

    test('says when a set price changed, and nothing else changes silently (§3.2)', () async {
      final p = await phone();
      await add(p);
      expect((await priced(p, 9500)).lines.single.changedFrom, isNull);
      var c = await priced(p, 9900);
      expect((c.lines.single.changedFrom, c.amounts!.totalSantim), (9500, 9900));

      // Kept at the old price: a changed price, which needs sales.discount.
      final id = c.lines.single.line.id;
      await p.carts.setPrice(id, 9500, reason: 'Agreed');
      c = await priced(p, 9900);
      expect((c.lines.single.changedFrom, c.amounts!.totalSantim, c.needsDiscountPermission), (null, 9500, true));

      // Or accepted.
      await p.carts.setPrice(id, null);
      await p.carts.priceSeen(id, 9900);
      c = await priced(p, 9900);
      expect((c.lines.single.changedFrom, c.amounts!.totalSantim, c.needsDiscountPermission), (null, 9900, false));

      // Another price level was the person's own choice.
      await p.carts.setPriceLevel(c.cart.id, 'pl-wholesale');
      expect((await p.carts.cart('l1', 'u1'))!.lines.single.seenPriceSantim, isNull);
    });

    test('a price typed where none is set needs no permission; without one there is no total', () async {
      final p = await phone();
      await add(p, set: null, typed: 8000);
      expect((await priced(p, null)).needsDiscountPermission, isFalse);
      expect((await priced(p, null)).amounts!.totalSantim, 8000);
      await p.carts.setPrice((await p.carts.cart('l1', 'u1'))!.lines.single.id, null);
      final c = await priced(p, null);
      expect((c.amounts, c.missingPrice, c.discountTooLarge), (null, true, false));
    });

    test('a discount above the lines gives no total; a tax-exempt product has no tax', () async {
      final p = await phone();
      await add(p);
      final id = (await p.carts.cart('l1', 'u1'))!.id;
      await p.carts.setDiscount(id, 9501);
      expect((await priced(p, 9500)).discountTooLarge, isTrue);
      await p.carts.setDiscount(id, 500, reason: 'Friend');
      expect((await priced(p, 9500, tax: vat)).amounts!.taxSantim, 1174);
      await (p.db.update(p.db.cachedProducts)).write(const CachedProductsCompanion(taxExempt: Value(true)));
      expect((await priced(p, 9500, tax: vat)).amounts!.taxSantim, 0);
    });

    test('quick taps all count, and the last line takes the cart and its discount along', () async {
      final p = await phone();
      await add(p);
      var cart = (await p.carts.cart('l1', 'u1'))!;
      final id = cart.lines.single.id;
      await Future.wait([p.carts.changeQuantity(id, 1000), p.carts.changeQuantity(id, 1000), p.carts.changeQuantity(id, 1000)]);
      expect((await p.carts.cart('l1', 'u1'))!.lines.single.quantityMilli, 4000);
      await p.carts.changeQuantity(id, -4000);
      expect((await p.carts.cart('l1', 'u1'))!.lines.single.quantityMilli, 4000, reason: 'never to nothing');

      await add(p, unit: carton, set: 108000);
      await p.carts.setDiscount(cart.id, 500, reason: 'Friend');
      await p.carts.remove(id);
      expect((await p.carts.cart('l1', 'u1'))!.discountSantim, 500);
      cart = (await p.carts.cart('l1', 'u1'))!;
      await p.carts.remove(cart.lines.single.id);
      expect(await p.carts.cart('l1', 'u1'), isNull);
    });

    test('says why it can’t be paid', () async {
      final p = await phone();
      await add(p);
      final cart = (await p.carts.cart('l1', 'u1'))!;
      expect((await priced(p, 9500)).problem(mayDiscount: false), isNull);
      expect((await priced(p, null)).problem(mayDiscount: true), CartProblem.missingPrice);
      await p.carts.setDiscount(cart.id, 100);
      expect((await priced(p, 9500)).problem(mayDiscount: false), CartProblem.notAllowed);
      expect((await priced(p, 9500)).problem(mayDiscount: true), isNull);
      await p.carts.setDiscount(cart.id, 9501);
      expect((await priced(p, 9500)).problem(mayDiscount: true), CartProblem.discountTooLarge);
      await p.carts.setPrice(cart.lines.single.id, maxSantim);
      await p.carts.setQuantity(cart.lines.single.id, 9999999000);
      expect((await priced(p, 9500)).problem(mayDiscount: true), CartProblem.amountTooLarge);
      await p.carts.remove(cart.lines.single.id);
    });

    test('tells its watchers about every change', () async {
      final p = await phone();
      final seen = <int?>[];
      final sub = p.carts.watch('l1', 'u1').listen((c) => seen.add(c?.lines.firstOrNull?.quantityMilli));
      await add(p);
      await add(p);
      await pumpEventQueue();
      expect(seen.last, 2000);
      await p.carts.clear((await p.carts.cart('l1', 'u1'))!.id);
      await pumpEventQueue();
      expect(seen.last, isNull);
      await sub.cancel();
    });
  });
}
