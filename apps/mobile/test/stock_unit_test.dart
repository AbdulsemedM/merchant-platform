import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/stock/stock.dart';
import 'package:stock_mobile/core/sync/stock_sync.dart';
import 'package:stock_mobile/core/sync/sync_service.dart';
import 'package:synclane/synclane.dart';

import 'test_app.dart';

// Slice 4 spec §8: the balance a phone shows is the pulled balance plus its
// own movements that balance doesn't include yet, whatever order pushes and
// pulls finish in.

const oilUnits = [
  ProductUnit(id: 'p1-bottle', key: 'bottle', factorMilli: 1000, isBase: true),
  ProductUnit(id: 'p1-carton', key: 'carton', factorMilli: 12000, isBase: false, sort: 1),
];

Future<AppDatabase> stockDb({int? lowStockMilli}) async {
  final db = memoryDatabase();
  addTearDown(db.close);
  await db.into(db.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'b1', name: 'Almaz Trading'));
  await db
      .into(db.cachedProducts)
      .insert(
        CachedProductsCompanion.insert(
          id: 'p1',
          businessId: 'b1',
          name: 'ዘይት',
          nameNorm: 'ዘይት',
          version: 1,
          lowStockMilli: Value(lowStockMilli),
        ),
      );
  for (final u in oilUnits) {
    await db
        .into(db.cachedProductUnits)
        .insert(
          CachedProductUnitsCompanion.insert(
            id: u.id,
            businessId: 'b1',
            productId: 'p1',
            unitKey: Value(u.key),
            factorMilli: u.factorMilli,
            isBase: u.isBase,
            sort: Value(u.sort),
          ),
        );
  }
  return db;
}

Future<void> localMove(AppDatabase db, String id, int quantityMilli, {String status = 'pending', int? balanceVersion}) => db
    .into(db.stockMovements)
    .insert(
      StockMovementsCompanion.insert(
        id: id,
        businessId: 'b1',
        locationId: 'l1',
        productId: 'p1',
        kind: 'adjustment',
        quantityMilli: quantityMilli,
        productUnitId: 'p1-bottle',
        factorMilli: 1000,
        enteredMilli: quantityMilli.abs(),
        actorUserId: 'u1',
        occurredAt: DateTime.utc(2026, 12, 10),
        status: Value(status),
        balanceVersion: Value(balanceVersion),
      ),
    );

Future<void> confirm(AppDatabase db, String id, int version) => (db.update(
  db.stockMovements,
)..where((m) => m.id.equals(id))).write(StockMovementsCompanion(status: const Value('confirmed'), balanceVersion: Value(version)));

Future<void> pulled(AppDatabase db, int quantityMilli, int version) =>
    storeBalance(db, 'b1', {'locationId': 'l1', 'productId': 'p1', 'quantityMilli': quantityMilli, 'version': version});

Future<int> shown(AppDatabase db) async => (await StockStore(db, CatalogStore(db)).watchLine('b1', 'l1', 'p1').first)!.quantityMilli;

void main() {
  test('a movement not sent yet counts on top of the pulled balance', () async {
    final db = await stockDb();
    await pulled(db, 20000, 1);
    await localMove(db, 'm1', -3000);
    expect(await shown(db), 17000);
  });

  test('confirmed before the pull that includes it: counted once', () async {
    final db = await stockDb();
    await pulled(db, 20000, 1);
    await localMove(db, 'm1', -3000);
    // The server applied it as version 3 (another phone made version 2).
    await confirm(db, 'm1', 3);
    expect(await shown(db), 17000);
    // A pull of version 2 (the other phone's sale, not ours yet).
    await pulled(db, 18000, 2);
    expect(await shown(db), 15000);
    // The pull of version 3 includes ours: it isn't added again, and is forgotten.
    await pulled(db, 15000, 3);
    expect(await shown(db), 15000);
    expect(await db.select(db.stockMovements).get(), isEmpty);
  });

  test('a pull that includes a movement whose answer was lost: counted twice until the retry answers', () async {
    final db = await stockDb();
    await pulled(db, 20000, 1);
    await localMove(db, 'm1', -3000);
    // The server applied it as version 2, but its answer never arrived; a
    // pull brings version 2. Still pending here, so it shows twice for now.
    await pulled(db, 17000, 2);
    expect(await shown(db), 14000);
    // The retry gets the stored answer (idempotent): version 2, already in.
    await confirm(db, 'm1', 2);
    expect(await shown(db), 17000);
  });

  test('an older pull never replaces a newer balance', () async {
    final db = await stockDb();
    await pulled(db, 15000, 3);
    await pulled(db, 20000, 1);
    expect(await shown(db), 15000);
  });

  test('a quarantined movement counts for nothing', () async {
    final db = await stockDb();
    await pulled(db, 20000, 1);
    await localMove(db, 'm1', -3000, status: 'quarantined');
    expect(await shown(db), 20000);
  });

  test('flags: below zero, and low at or below the level', () async {
    final db = await stockDb(lowStockMilli: 5000);
    final store = StockStore(db, CatalogStore(db));
    expect(await store.watchFlags('b1', 'l1').first, (negative: 0, low: 1));
    await pulled(db, 6000, 1);
    expect(await store.watchFlags('b1', 'l1').first, (negative: 0, low: 0));
    await localMove(db, 'm1', -1000);
    expect(await store.watchFlags('b1', 'l1').first, (negative: 0, low: 1));
    await localMove(db, 'm2', -7000);
    expect(await store.watchFlags('b1', 'l1').first, (negative: 1, low: 0));
    final negative = await store.watchLines('b1', 'l1', filter: StockFilter.negative).first;
    expect(negative.single.quantityMilli, -2000);
  });

  test('opening stock lists only products with no movement at the location', () async {
    final db = await stockDb();
    final store = StockStore(db, CatalogStore(db));
    expect(await store.watchLines('b1', 'l1', withoutStock: true).first, hasLength(1));
    await localMove(db, 'm1', 1000);
    expect(await store.watchLines('b1', 'l1', withoutStock: true).first, isEmpty);
    expect(await store.watchLines('b1', 'other', withoutStock: true).first, hasLength(1));
  });

  test('the balance after each waiting movement counts back from the balance shown', () {
    StockMove move(String id, int quantityMilli) => StockMove(
      id: id,
      kind: 'adjustment',
      quantityMilli: quantityMilli,
      productUnitId: 'p1-bottle',
      factorMilli: 1000,
      enteredMilli: quantityMilli.abs(),
      occurredAt: DateTime.utc(2026, 12, 10),
    );
    // 10 pulled, then +5, then −3: 12 shown.
    expect(balancesAfter(12000, [move('m2', -3000), move('m1', 5000)]), [12000, 15000]);
    expect(balancesAfter(12000, const []), isEmpty);
  });

  group('units', () {
    const oil = Product(id: 'p1', name: 'ዘይት', version: 1, units: oilUnits);

    test('2.5 cartons of 12 are 30 bottles; finer than a thousandth is refused', () {
      expect(toBaseMilli(2500, 12000), 30000);
      expect(toBaseMilli(1, 1), isNull);
      expect(toBaseMilli(1000, 1), 1);
    });

    test('a quantity in the largest unit that fits, and the rest in the base unit', () {
      expect(splitIntoUnits(30000, oil), [(oilUnits[1], 2000), (oilUnits[0], 6000)]);
      expect(splitIntoUnits(-24000, oil), [(oilUnits[1], -2000)]);
      expect(splitIntoUnits(11000, oil), isNull);
    });
  });

  test('changes are sent one at a time, in the order they were made', () async {
    final db = await stockDb();
    final server = _SlowTransport();
    final sync = SyncService(db: db, transport: server, activeBusiness: () => 'b1');
    addTearDown(sync.dispose);
    await sync.ready;
    final ids = [for (var i = 0; i < 5; i++) 'm$i'];
    for (final id in ids) {
      await sync.stock.move(
        'b1',
        actorId: 'u1',
        id: id,
        locationId: 'l1',
        productId: 'p1',
        kind: 'adjustment',
        direction: 'out',
        reason: 'damaged',
        productUnitId: 'p1-bottle',
        factorMilli: 1000,
        enteredMilli: 1000,
        occurredAt: DateTime.utc(2026, 12, 24),
      );
    }
    await sync.syncNow();
    expect(server.applied, ids);
  });
}

/// Applies each write after a while, the first ones slowest, as a bad connection does.
class _SlowTransport implements SyncTransport {
  final List<Object?> applied = [];
  int _writes = 0;

  @override
  Future<void> close() async {}

  @override
  Future<SyncResponse> send(SyncRequest request) async {
    if (request.method == SyncHttpMethod.get) {
      return SyncResponse(statusCode: 200, body: const {'changes': <Object>[], 'nextCursor': '1.0', 'hasMore': false});
    }
    await Future<void>.delayed(Duration(milliseconds: 50 - 10 * _writes++));
    applied.add((request.body! as Map)['id']);
    return SyncResponse(statusCode: 202, body: const {'status': 'quarantined'});
  }
}
