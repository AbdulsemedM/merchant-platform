import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/customers/customers.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/db/identity_cache.dart';
import 'package:stock_mobile/core/sales/sales.dart';
import 'package:stock_mobile/core/sync/classifier.dart';
import 'package:stock_mobile/core/sync/customer_sync.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:stock_mobile/core/sync/sync_service.dart';
import 'package:synclane/synclane.dart';

import 'test_app.dart';

// Slice 6 spec §4 and §8: customers on the phone, what they owe, and money
// received, online or not.

const shopLocation = Location(id: 'l1', kind: LocationKind.shop, name: 'Merkato shop', code: 'ME', canSell: true, active: true, version: 1);
const bottle = ProductUnit(id: 'p1-bottle', key: 'bottle', factorMilli: 1000, isBase: true);
const oil = Product(id: 'p1', name: 'ዘይት 1 ሊትር', version: 1, units: [bottle]);
final at = DateTime.utc(2026, 12, 24, 9);

class Phone {
  Phone(this.db, this.api) : sync = SyncService(db: db, transport: api.sync, activeBusiness: () => 'b1');

  final AppDatabase db;
  final FakeApi api;
  final SyncService sync;
  late final customers = CustomerStore(db);

  Future<Customer> one(String id) async => (await customers.one('b1', id))!;
  Future<int> owed(String id) async => (await one(id)).owedSantim;
  Future<List<CustomerEntry>> waiting(String id) => customers.watchWaiting(id).first;
  Future<List<String>> find(String query, {CustomerFilter filter = CustomerFilter.all}) async =>
      [for (final c in await customers.watch('b1', query: query, filter: filter).first) c.name];

  Future<void> add(String id, String name, {String? phone, String? note}) =>
      sync.customers.create('b1', actorId: 'u1', id: id, name: name, phone: phone, note: note);

  Future<String> receive(String id, String customerId, int santim, {DateTime? occurredAt, List<Payment>? payments}) async => sync.customers.receive(
    'b1',
    id: id,
    actorId: 'u1',
    actorName: 'Almaz',
    customer: await one(customerId),
    location: shopLocation,
    deviceCode: 'D01',
    payments: payments ?? [Payment(id: '$id-pay', method: 'cash', amountSantim: santim)],
    occurredAt: occurredAt ?? at,
  );

  /// [bottles] of oil at 95.00; what isn't paid is on credit.
  Future<String> sell(String id, {String? customerId, int bottles = 1, required int paidSantim, int? creditSantim}) async {
    final customer = customerId == null ? null : await one(customerId);
    return sync.sales.complete(
      'b1',
      id: id,
      actorId: 'u1',
      location: shopLocation,
      deviceCode: 'D01',
      priceLevelId: 'pl-retail',
      tax: null,
      lines: [
        (
          id: '$id-line',
          product: oil,
          unit: bottle,
          quantityMilli: bottles * 1000,
          listPriceSantim: 9500,
          priceSantim: 9500,
          priceReason: null,
          taxRateBp: 0,
        ),
      ],
      payments: [if (paidSantim > 0) Payment(id: '$id-pay', method: 'cash', amountSantim: paidSantim)],
      customer: customer,
      creditSantim: creditSantim ?? (customer == null ? 0 : bottles * 9500 - paidSantim),
      occurredAt: at,
    );
  }

  /// One bottle of [saleId] back.
  Future<String> giveBack(String id, String saleId, {required int creditSantim, int moneySantim = 0}) async {
    final sale = (await SalesStore(db).sale(saleId))!;
    return sync.sales.giveBack(
      'b1',
      id: id,
      actorId: 'u1',
      sale: sale,
      location: shopLocation,
      deviceCode: 'D01',
      lines: [(id: '$id-line', line: sale.lines.single, quantityMilli: 1000, restock: true)],
      reason: 'Broken',
      payments: [if (moneySantim > 0) Payment(id: '$id-pay', method: 'cash', amountSantim: moneySantim)],
      creditSantim: creditSantim,
      occurredAt: at,
    );
  }
}

/// A phone of [shop]; [seed] puts customers on the server first.
Future<Phone> phone({void Function(FakeSyncServer server)? seed, FakeApi? api}) async {
  final db = memoryDatabase();
  final p = Phone(db, api ?? FakeApi());
  addTearDown(() async {
    await p.sync.dispose();
    await db.close();
  });
  await IdentityCache(db).saveAccess('u1', shop, ownerAccess);
  seed?.call(p.api.sync);
  await p.sync.syncNow();
  return p;
}

void main() {
  test('the same phone number written in other ways has the same digits', () {
    for (final typed in ['0911223344', '0911 22 33 44', '+251911223344', '251-911-223344', '911223344']) {
      expect(phoneDigits(typed), '911223344', reason: typed);
    }
    // A landline, and another country's.
    expect(phoneDigits('011 551 2345'), '0115512345');
    expect(phoneDigits('+1 202 555 0100'), '12025550100');
    expect(phoneDigits(null), '');
  });

  group('the lists', () {
    late Phone p;
    setUp(() async {
      p = await phone(
        seed: (server) => server
          ..seedCustomer('c1', 'አበበ ከበደ', phone: '+251911223344', owedSantim: 50000)
          ..seedCustomer('c2', 'Chaltu Bekele', phone: '+251722000111', owedSantim: 120000)
          ..seedCustomer('c3', 'Hassan')
          ..seedCustomer('c4', 'Sara', owedSantim: -2000)
          ..seedCustomer('c5', 'Old customer', owedSantim: 700, archived: true)
          ..seedCustomer('c6', 'Gone', archived: true),
      );
    });

    test('who owes comes first, largest first, with those who paid ahead last, archived or not', () async {
      expect(await p.find('', filter: CustomerFilter.owing), ['Chaltu Bekele', 'አበበ ከበደ', 'Old customer', 'Sara']);
      expect(await p.find(''), ['Chaltu Bekele', 'Hassan', 'Sara', 'አበበ ከበደ']);
      expect(await p.find('', filter: CustomerFilter.archived), ['Gone', 'Old customer']);
      expect(await p.customers.watchTotalOwed('b1').first, 170700, reason: 'what Sara paid ahead isn’t taken off');
    });

    test('a search finds a name or a number, whoever owes', () async {
      expect(await p.find('hass', filter: CustomerFilter.owing), ['Hassan']);
      expect(await p.find('ኣበበ'), ['አበበ ከበደ'], reason: 'letters of one sound');
      for (final number in ['0911 22', '+2519112', '911223344']) {
        expect(await p.find(number), ['አበበ ከበደ'], reason: number);
      }
      expect(await p.find('old'), ['Old customer'], reason: 'still owes');
      expect(await p.find('gone'), isEmpty);
      expect(await p.find('100%'), isEmpty);
      expect(await p.find('Sara 9'), isEmpty, reason: 'a name with a digit isn’t a number');
    });

    test('someone alike is found by number first, then by name', () async {
      final number = await p.customers.alike('b1', name: 'hassan', phone: '0911223344');
      expect((number!.customer.id, number.samePhone), ('c1', true));
      final name = await p.customers.alike('b1', name: ' HASSAN ', phone: '0999');
      expect((name!.customer.id, name.samePhone), ('c3', false));
      expect(await p.customers.alike('b1', name: 'Hassan', exceptId: 'c3'), isNull);
      expect(await p.customers.alike('b1', name: 'Someone new', phone: ''), isNull);
    });
  });

  test('offline: a new customer pays; the customer is sent before the payment, each once', () async {
    final p = await phone();
    p.api.sync.offline = true;
    await p.add('c1', 'Abebe', phone: '0911223344');
    expect(await p.receive('m1', 'c1', 20000), 'ME-D01-000001');
    expect(await p.owed('c1'), -20000);
    expect((await p.one('c1')).lastPaidAt, at.toLocal());
    expect((await p.waiting('c1')).single.number, 'ME-D01-000001');

    // Recording it again is the same payment.
    expect(await p.receive('m1', 'c1', 20000), 'ME-D01-000001');
    expect(await p.sync.unsent('b1'), 2);

    p.api.sync.offline = false;
    await p.sync.syncNow();
    expect([for (final w in p.api.sync.writes) w.path], ['/businesses/b1/customers', '/businesses/b1/customer-payments']);
    expect(p.api.sync.writes.last.headers['X-Actor-Id'], 'u1');
    expect(await p.sync.unsent('b1'), 0);
    expect(await p.owed('c1'), -20000);
    expect(await p.waiting('c1'), isEmpty, reason: 'the balance includes it');
    await p.sync.syncNow();
    final customer = await p.one('c1');
    expect((customer.phone, customer.version), ('+251911223344', 1), reason: 'as the server writes it');

    final receipt = (await p.customers.payment('m1'))!;
    expect((receipt.customerName, receipt.totalSantim, receipt.owedAfterSantim, receipt.payments.single.method), ('Abebe', 20000, -20000, 'cash'));
  });

  test('two phones collect the same debt: both count, whatever arrives first', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
    p.api.sync.offline = true;
    await p.receive('m1', 'c1', 50000);
    expect(await p.owed('c1'), 0);
    p.api.sync.oweElsewhere('c1', -50000, kind: 'payment', at: at);
    p.api.sync.offline = false;
    await p.sync.syncNow();
    expect(await p.owed('c1'), -50000);
    await p.sync.syncNow();
    expect(await p.owed('c1'), -50000);
  });

  test('a balance pulled while an entry waits doesn’t count it twice', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
    p.api.sync.offline = true;
    await p.receive('m1', 'c1', 10000);
    // Another sale reaches the server while this one waits.
    p.api.sync.oweElsewhere('c1', 30000, kind: 'sale', at: at);
    p.api.sync
      ..offline = false
      ..writesOffline = true;
    await p.sync.syncNow();
    expect(await p.owed('c1'), 70000, reason: '500 + 300 − 100, the payment still waiting');
    p.api.sync.writesOffline = false;
    await p.sync.syncNow();
    expect(await p.owed('c1'), 70000);
    expect(await p.waiting('c1'), isEmpty);
  });

  test('held for the owner: it doesn’t count until accepted, and then once', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
    p.api.sync.quarantineCustomers = true;
    await p.receive('m1', 'c1', 20000);
    await p.sync.syncNow();
    expect(await p.owed('c1'), 50000);
    expect((await p.waiting('c1')).single.status, SaleStatus.quarantined);
    expect(owedAfter(50000, await p.waiting('c1')), [null]);

    p.api.sync.review('held-1', accept: true);
    await p.sync.syncNow();
    expect(await p.owed('c1'), 30000);
  });

  test('what they owed after each waiting entry, newest first', () {
    CustomerEntry entry(int amount, [SaleStatus status = SaleStatus.pending]) =>
        CustomerEntry(id: '$amount', kind: 'correction', amountSantim: amount, locationId: 'l1', occurredAt: at, status: status);
    expect(owedAfter(300, [entry(-200), entry(999, SaleStatus.quarantined), entry(400)]), [300, null, 500]);
  });

  test('discarding a new customer drops the money received from them', () async {
    final p = await phone();
    p.api.sync.offline = true;
    await p.add('c1', 'Abebe');
    await p.sync.customers.update('b1', 'c1', actorId: 'u1', note: (to: 'Near the bank'));
    await p.receive('m1', 'c1', 20000);
    final create = (await p.sync.waiting('b1')).firstWhere((o) => o.entityName == SyncedEntity.customers && o.operationType == SyncOperationType.create);
    await p.sync.discard(create);
    expect(await p.customers.one('b1', 'c1'), isNull);
    expect(await p.customers.payment('m1'), isNull);
    expect(await p.waiting('c1'), isEmpty);
    p.api.sync.offline = false;
    await p.sync.syncNow();
    expect(p.api.sync.writes, isEmpty);
  });

  test('discarding an edit or a payment puts back what was there', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', phone: '+251911223344', owedSantim: 50000));
    p.api.sync.offline = true;
    await p.sync.customers.update('b1', 'c1', actorId: 'u1', name: 'Abebe K.', phone: (to: null), creditLimit: (to: 100000), archived: true);
    await p.receive('m1', 'c1', 20000);
    for (final o in await p.sync.waiting('b1')) {
      await p.sync.discard(o);
    }
    final c = await p.one('c1');
    expect((c.name, c.phone, c.creditLimitSantim, c.archived, c.owedSantim), ('Abebe', '+251911223344', null, false, 50000));
    expect(await p.find('0911'), ['Abebe']);
  });

  group('two people change one customer (§3.7)', () {
    test('different details: both changes are kept', () async {
      final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', phone: '+251911223344'));
      p.api.sync.offline = true;
      await p.sync.customers.update('b1', 'c1', actorId: 'u1', phone: (to: '0922334455'));
      p.api.sync.changeCatalogElsewhere(SyncedEntity.customers, 'c1', {'note': 'Pays on Fridays'});
      p.api.sync.offline = false;
      await p.sync.syncNow();
      await p.sync.syncNow();
      final server = p.api.sync.catalog[SyncedEntity.customers]!['c1']!;
      expect((server['phone'], server['note']), ('+251922334455', 'Pays on Fridays'));
      final c = await p.one('c1');
      expect((c.phone, c.note), ('+251922334455', 'Pays on Fridays'));
    });

    group('criterion 8: the same detail', () {
      /// Both changed the note; only this phone the number, only the other the limit.
      Future<(Phone, SyncOperation)> asked({bool phoneToo = true}) async {
        final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', phone: '+251911223344'));
        p.api.sync.offline = true;
        await p.sync.customers.update('b1', 'c1', actorId: 'u1', note: (to: 'Mine'), phone: (to: phoneToo ? '0922334455' : '+251911223344'));
        p.api.sync.changeCatalogElsewhere(SyncedEntity.customers, 'c1', {'note': 'Theirs', 'creditLimitSantim': 700});
        p.api.sync.offline = false;
        await p.sync.syncNow();
        final op = (await p.sync.waiting('b1')).single;
        expect(op.status, SyncOperationStatus.conflict);
        expect(changedByBoth(op, (await p.sync.conflict(op.id))!), {'note': (mine: 'Mine', theirs: 'Theirs')});
        return (p, op);
      }

      Future<void> settled(Phone p, {required String note, required String phone}) async {
        await p.sync.syncNow();
        await p.sync.syncNow();
        final server = p.api.sync.catalog[SyncedEntity.customers]!['c1']!;
        expect((server['note'], server['phone'], server['creditLimitSantim']), (note, phone, 700));
        final c = await p.one('c1');
        expect((c.note, c.phone, c.creditLimitSantim), (note, phone, 700));
        expect(await p.sync.unsent('b1'), 0);
      }

      test('sales and payments don’t wait for the answer', () async {
        final (p, _) = await asked();
        await p.receive('p1', 'c1', 2000);
        await p.sync.syncNow();
        expect(p.api.sync.customerBalances['c1']!['balanceSantim'], -2000);
        expect((await p.sync.waiting('b1')).single.entityName, SyncedEntity.customers);
      });

      test('keeping mine sends it over theirs', () async {
        final (p, op) = await asked();
        await p.sync.settle(op, keepMine: true);
        await settled(p, note: 'Mine', phone: '+251922334455');
      });

      test('keeping theirs still sends what only I changed', () async {
        final (p, op) = await asked();
        await p.sync.settle(op, keepMine: false);
        expect((await p.one('c1')).note, 'Theirs', reason: 'shown at once');
        await settled(p, note: 'Theirs', phone: '+251922334455');
      });

      test('keeping theirs sends nothing when that was all, and a second tap does nothing', () async {
        final (p, op) = await asked(phoneToo: false);
        final sent = p.api.sync.writes.length;
        await p.sync.settle(op, keepMine: false);
        await p.sync.settle(op, keepMine: true);
        await settled(p, note: 'Theirs', phone: '+251911223344');
        expect(p.api.sync.writes.length, sent);
        expect(p.sync.wasAsked(op.id), isTrue);
      });
    });

    test('a number the server wrote differently isn’t a conflict', () async {
      final p = await phone();
      p.api.sync.offline = true;
      await p.add('c1', 'Abebe', phone: '0911223344');
      p.api.sync.offline = false;
      await p.sync.syncNow();
      // Not pulled again yet: this phone still has it as typed.
      p.api.sync.offline = true;
      await p.sync.customers.update('b1', 'c1', actorId: 'u1', phone: (to: '0922334455'));
      p.api.sync.changeCatalogElsewhere(SyncedEntity.customers, 'c1', {'note': 'Theirs'});
      p.api.sync.offline = false;
      await p.sync.syncNow();
      await p.sync.syncNow();
      final server = p.api.sync.catalog[SyncedEntity.customers]!['c1']!;
      expect((server['phone'], server['note']), ('+251922334455', 'Theirs'));
    });
  });

  test('criterion 9: a phone that may no longer see customers deletes them, but not one still to be sent', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
    p.api.sync.offline = true;
    await p.add('c2', 'Added offline');
    p.api.accessResult = const BusinessAccess(
      membershipId: 'm3',
      businessWideRole: null,
      permissionsByLocation: {
        'l1': {'stock.view'},
      },
      deviceCode: 'D01',
    );
    p.api.sync
      ..offline = false
      ..expiredFeeds.addAll(['sync/customers/changes', 'sync/customer-balances/changes'])
      ..writesOffline = true;
    await p.sync.syncNow();
    expect(await p.find(''), ['Added offline']);
    expect(await p.db.select(p.db.cachedCustomerBalances).get(), isEmpty);
    p.api.sync.writesOffline = false;
    await p.sync.syncNow();
    expect(p.api.sync.catalog[SyncedEntity.customers]!['c2']!['name'], 'Added offline');
  });

  test('old receipts are forgotten, one not sent yet isn’t', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
    await p.receive('m1', 'c1', 1000, occurredAt: DateTime.utc(2026, 10));
    await p.sync.syncNow();
    p.api.sync.offline = true;
    await p.receive('m2', 'c1', 1000, occurredAt: DateTime.utc(2026, 10));
    await p.customers.forgetBefore(DateTime.utc(2026, 11));
    expect(await p.customers.payment('m1'), isNull);
    expect((await p.customers.payment('m2'))!.payments, hasLength(1));
    expect(await p.owed('c1'), 48000);
  });

  group('selling on credit (§4.3, §4.5)', () {
    Future<Phone> withOil({int owedSantim = 0}) async {
      final api = FakeApi();
      api.sync
        ..catalog[SyncedEntity.products]!['p1'] = {
          'id': 'p1',
          'name': oil.name,
          'categoryId': null,
          'code': null,
          'taxExempt': false,
          'archived': false,
          'lowStockMilli': null,
          'version': 1,
          'units': [
            {'id': bottle.id, 'key': 'bottle', 'name': null, 'factorMilli': 1000, 'isBase': true, 'sort': 0, 'archived': false},
          ],
        }
        ..seedCustomer('c1', 'Abebe', owedSantim: owedSantim);
      return phone(api: api);
    }

    test('criterion 1: offline, a new customer owes the rest at once; both reach the server once, in order', () async {
      final p = await withOil();
      p.api.sync.offline = true;
      await p.add('c2', 'Meron');
      await p.sell('s1', customerId: 'c2', bottles: 3, paidSantim: 10000);
      expect(await p.owed('c2'), 18500);
      expect((await SalesStore(p.db).sale('s1'))!.creditSantim, 18500);
      p.api.sync.offline = false;
      await p.sync.syncNow();
      expect([for (final w in p.api.sync.writes) w.path.split('/').last], ['customers', 'sales']);
      expect(p.api.sync.customerBalances['c2']!['balanceSantim'], 18500);
      expect(await p.owed('c2'), 18500);
      expect(await p.waiting('c2'), isEmpty);
      await p.sync.syncNow();
      expect(await p.owed('c2'), 18500);
    });

    test('a sale paid in full by a customer is in their history, and owes nothing', () async {
      final p = await withOil(owedSantim: 700);
      p.api.sync.offline = true;
      await p.sell('s1', customerId: 'c1', paidSantim: 9500);
      expect(await p.owed('c1'), 700);
      final entry = (await p.waiting('c1')).single;
      expect((entry.kind, entry.amountSantim, entry.totalSantim), ('sale', 0, 9500));
    });

    test('nobody owes without a customer, and the parts must be the total', () async {
      final p = await withOil();
      await expectLater(p.sell('s1', paidSantim: 9000), throwsArgumentError);
      await expectLater(p.sell('s1', customerId: 'c1', paidSantim: 9000, creditSantim: 400), throwsArgumentError);
      expect(await p.waiting('c1'), isEmpty);
    });

    test('criterion 2: held, neither the debt nor the stock changes until it’s accepted', () async {
      final p = await withOil(owedSantim: 700);
      p.api.sync.quarantineSales = true;
      await p.sell('s1', customerId: 'c1', paidSantim: 0);
      expect(await p.owed('c1'), 10200);
      await p.sync.syncNow();
      expect(await p.owed('c1'), 700);
      expect((await p.waiting('c1')).single.status, SaleStatus.quarantined);
      p.api.sync.review('held-1', accept: true);
      await p.sync.syncNow();
      expect(await p.owed('c1'), 10200);
    });

    test('criterion 5: returned in three parts, the debt goes down by exactly what they were worth', () async {
      final p = await withOil(owedSantim: 700);
      await p.sell('s1', customerId: 'c1', bottles: 3, paidSantim: 0);
      p.api.sync.offline = true;
      for (final (i, owed) in [19700, 10200, 700].indexed) {
        await p.giveBack('r$i', 's1', creditSantim: 9500);
        expect(await p.owed('c1'), owed);
      }
      p.api.sync.offline = false;
      await p.sync.syncNow();
      expect(await p.owed('c1'), 700);
      expect(p.api.sync.customerBalances['c1']!['balanceSantim'], 700);
      final returns = p.api.sync.writes.where((w) => w.path.endsWith('sale-returns'));
      expect(returns.map((w) => (w.body! as Map)['payments']), everyElement(isEmpty));
    });

    test('part of a return is money when the debt is less', () async {
      final p = await withOil();
      await p.sell('s1', customerId: 'c1', bottles: 2, paidSantim: 15000);
      await p.giveBack('r1', 's1', creditSantim: 4000, moneySantim: 5500);
      expect(await p.owed('c1'), 0);
      await p.sync.syncNow();
      expect(p.api.sync.customerBalances['c1']!['balanceSantim'], 0);
    });

    test('discarding a new customer drops their sale and its return; discarding a sale puts the debt back', () async {
      final p = await withOil(owedSantim: 700);
      p.api.sync.offline = true;
      await p.sell('s1', customerId: 'c1', paidSantim: 0);
      await p.sync.discard((await p.sync.waiting('b1')).single);
      expect(await p.owed('c1'), 700);

      await p.add('c2', 'Meron');
      await p.sell('s2', customerId: 'c2', paidSantim: 0);
      await p.giveBack('r2', 's2', creditSantim: 9500);
      await p.sync.discard((await p.sync.waiting('b1')).last);
      expect(await p.sync.unsent('b1'), 0);
      expect(await p.db.select(p.db.localSales).get(), isEmpty);
      expect(await p.db.select(p.db.localReturns).get(), isEmpty);
      expect(await p.db.select(p.db.localCustomerEntries).get(), isEmpty);
      expect(await p.db.select(p.db.stockMovements).get(), isEmpty);
    });
  });

  group('old debts and corrections (§3.5)', () {
    Future<void> correct(Phone p, String id, int santim, {String? reason, String? note, String customerId = 'c1'}) async => p.sync.customers.correct(
      'b1',
      id: id,
      actorId: 'u1',
      customer: await p.one(customerId),
      location: shopLocation,
      reason: reason,
      amountSantim: santim,
      note: note,
      occurredAt: at,
    );

    test('offline, for a new customer: each counts at once and reaches the server once, after the customer', () async {
      final p = await phone();
      p.api.sync.offline = true;
      await p.add('c1', 'Abebe');
      await correct(p, 'e1', 90000);
      await correct(p, 'e1', 90000);
      await correct(p, 'e2', -20000, reason: 'wont_be_paid');
      await correct(p, 'e3', 500, reason: 'other', note: 'Counted again');
      expect(await p.owed('c1'), 70500);
      p.api.sync.offline = false;
      await p.sync.syncNow();
      expect([for (final w in p.api.sync.writes) w.path.split('/').last], ['customers', 'customer-entries', 'customer-entries', 'customer-entries']);
      expect(p.api.sync.customerBalances['c1']!['balanceSantim'], 70500);
      expect(await p.owed('c1'), 70500);
      expect(await p.waiting('c1'), isEmpty);
      final other = p.api.sync.customerEntries.last;
      expect((other['kind'], other['reason'], other['note']), ('correction', 'other', 'Counted again'));
    });

    test('an old debt entered on another phone already is refused, and discarding it puts the debt right', () async {
      final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
      await correct(p, 'e1', 90000);
      await p.sync.syncNow();
      final op = (await p.sync.waiting('b1')).single;
      expect((op.status, apiErrorCode(op.lastError)), (SyncOperationStatus.rejected, 'opening_exists'));
      await p.sync.discard(op);
      expect(await p.owed('c1'), 50000);
    });

    test('held for the owner, it doesn’t count until accepted', () async {
      final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe', owedSantim: 50000));
      p.api.sync.quarantineCustomers = true;
      await correct(p, 'e1', -1000, reason: 'mistake');
      await p.sync.syncNow();
      expect(await p.owed('c1'), 50000);
      p.api.sync.review('held-1', accept: true);
      await p.sync.syncNow();
      expect(await p.owed('c1'), 49000);
    });

    test('discarding a new customer drops their corrections', () async {
      final p = await phone();
      p.api.sync.offline = true;
      await p.add('c1', 'Abebe');
      await correct(p, 'e1', 90000);
      await p.sync.discard((await p.sync.waiting('b1')).last);
      expect(await p.sync.unsent('b1'), 0);
      expect(await p.db.select(p.db.localCustomerEntries).get(), isEmpty);
    });

    test('what the server would refuse isn’t recorded', () async {
      final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe'));
      await expectLater(correct(p, 'e1', 0), throwsArgumentError);
      await expectLater(correct(p, 'e1', -5), throwsArgumentError);
      await expectLater(correct(p, 'e1', 5, reason: 'wont_be_paid'), throwsArgumentError);
      await expectLater(correct(p, 'e1', 5, reason: 'other'), throwsArgumentError);
      expect(await p.sync.unsent('b1'), 0);
    });
  });

  test('money received must be what its parts add up to, and above zero', () async {
    final p = await phone(seed: (server) => server.seedCustomer('c1', 'Abebe'));
    expect(() => p.receive('m1', 'c1', 0), throwsArgumentError);
    await expectLater(
      p.receive('m2', 'c1', 0, payments: const [Payment(id: 'x', method: 'cash', amountSantim: 500, tenderedSantim: 400)]),
      throwsArgumentError,
    );
    expect(await p.owed('c1'), 0);
    expect(await p.receive('m3', 'c1', 500), 'ME-D01-000001', reason: 'a refused one takes no number');
  });
}
