import type { INestApplication } from '@nestjs/common';
import { sql } from 'drizzle-orm';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { TenantDb } from '../src/database/tenant-db.js';
import { balanceId } from '../src/stock/ledger.js';
import { createTestApp, FakeMailer, randomPhone, type Session, signUp } from './helpers.js';

/** Slice 4 spec §10, the API side. */
describe('Stock (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();

  beforeAll(async () => {
    app = await createTestApp(mailer);
  });
  afterAll(async () => {
    await app.close();
  });

  async function ownerWithBusiness() {
    const owner = await signUp(app, mailer);
    await owner.patch('/me', { name: 'Almaz', phone: randomPhone() }).expect(200);
    const businessId = uuid();
    const shopId = uuid();
    await owner
      .post('/businesses', {
        id: businessId,
        name: 'Almaz Trading',
        type: 'wholesale',
        firstLocation: { id: shopId, name: 'Merkato shop' },
      })
      .expect(201);
    return { owner, businessId, shopId, base: `/businesses/${businessId}` };
  }

  async function join(owner: Session, base: string, body: object) {
    const email = `staff-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Staff', ...body }).expect(201);
    const person = await signUp(app, mailer, email);
    await person.patch('/me', { name: 'Kebede', phone: randomPhone() }).expect(200);
    await person.post(`/invitations/${invite.body.id}/accept`).expect(200);
    return { person, memberId: invite.body.id as string };
  }

  /** Cooking oil: bottles, and cartons of 12. */
  async function oil(owner: Session, base: string) {
    const ids = { productId: uuid(), bottle: uuid(), carton: uuid() };
    factors.set(ids.carton, 12_000);
    await owner
      .post(`${base}/products`, {
        id: ids.productId,
        name: 'ዘይት 1 ሊትር',
        lowStockMilli: 24_000,
        units: [
          { id: ids.bottle, key: 'bottle', factorMilli: 1000, isBase: true },
          { id: ids.carton, key: 'carton', factorMilli: 12_000, isBase: false, sort: 1 },
        ],
      })
      .expect(201);
    return ids;
  }

  const at = '2026-12-10T09:00:00Z';
  /** The factor each unit had when the phone read it: phones send it with every quantity (§4.1). */
  const factors = new Map<string, number>();
  const factorOf = (productUnitId: string) => factors.get(productUnitId) ?? 1000;

  const opening = (locationId: string, productId: string, productUnitId: string, enteredMilli: number, over: object = {}) => ({
    id: uuid(),
    locationId,
    productId,
    kind: 'opening',
    productUnitId,
    factorMilli: factorOf(productUnitId),
    enteredMilli,
    occurredAt: at,
    ...over,
  });
  const adjust = (
    locationId: string,
    productId: string,
    productUnitId: string,
    direction: 'in' | 'out',
    enteredMilli: number,
    reason: string,
    over: object = {},
  ) => ({ id: uuid(), locationId, productId, kind: 'adjustment', direction, reason, productUnitId, factorMilli: factorOf(productUnitId), enteredMilli, occurredAt: at, ...over });

  async function balanceOf(person: Session, base: string, locationId: string, productId: string) {
    const changes: { entityId: string; data: { quantityMilli: number; version: number } }[] = [];
    let cursor: string | undefined;
    for (;;) {
      const page = await person.get(`${base}/sync/stock-balances/changes${cursor ? `?cursor=${cursor}` : ''}`).expect(200);
      changes.push(...page.body.changes);
      cursor = page.body.nextCursor;
      if (!page.body.hasMore) break;
    }
    return changes.findLast((c) => c.entityId === balanceId(locationId, productId))?.data;
  }

  describe('criterion 1: opening stock', () => {
    it('records opening stock typed in cartons as base thousandths, with the unit as typed', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, carton } = await oil(owner, base);

      const res = await owner
        .post(`${base}/stock/movements`, opening(shopId, productId, carton, 2500, { unitCostSantim: 105_000 }))
        .expect(201);
      expect(res.body.movement).toMatchObject({
        kind: 'opening',
        quantityMilli: 30_000,
        unitKey: 'carton',
        factorMilli: 12_000,
        enteredMilli: 2500,
        unitCostSantim: 105_000,
        balanceVersion: 1,
      });
      expect(res.body.balance).toMatchObject({ id: balanceId(shopId, productId), quantityMilli: 30_000, version: 1 });
      expect(await balanceOf(owner, base, shopId, productId)).toMatchObject({ quantityMilli: 30_000, version: 1 });
    });
  });

  describe('criterion 5: one opening stock per product and location', () => {
    it('refuses a second one, and a retry of the first answers the same movement', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle } = await oil(owner, base);
      const first = opening(shopId, productId, bottle, 10_000);
      const created = await owner.post(`${base}/stock/movements`, first).expect(201);

      const again = await owner.post(`${base}/stock/movements`, first).expect(200);
      expect(again.body.movement.id).toBe(created.body.movement.id);
      expect(again.body.balance.quantityMilli).toBe(10_000);

      const second = await owner.post(`${base}/stock/movements`, opening(shopId, productId, bottle, 5000)).expect(409);
      expect(second.body.code).toBe('opening_exists');
    });
  });

  describe('criteria 2 and 3: adjustments, offline phones, negative stock', () => {
    it('adds adjustments from two phones and lets the balance go below zero', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle, carton } = await oil(owner, base);
      const { person: keeper } = await join(owner, base, { locations: [{ locationId: shopId, role: 'storekeeper' }] });
      await owner.post(`${base}/stock/movements`, opening(shopId, productId, bottle, 5000)).expect(201);

      const damaged = await keeper.post(`${base}/stock/movements`, adjust(shopId, productId, carton, 'out', 1000, 'damaged')).expect(201);
      expect(damaged.body.movement).toMatchObject({ quantityMilli: -12_000, reason: 'damaged', balanceVersion: 2 });
      expect(damaged.body.balance.quantityMilli).toBe(-7000);

      const found = await owner.post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'in', 2000, 'found')).expect(201);
      expect(found.body.balance).toMatchObject({ quantityMilli: -5000, version: 3 });
      expect(await balanceOf(keeper, base, shopId, productId)).toMatchObject({ quantityMilli: -5000, version: 3 });
    });

    it('checks reasons: in or out, and a note for Other', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle } = await oil(owner, base);
      await owner.post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'in', 1000, 'damaged')).expect(400);
      await owner.post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'out', 1000, 'other')).expect(400);
      await owner
        .post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'out', 1000, 'other', { note: 'Given to the guard' }))
        .expect(201);
      await owner.post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'out', 0, 'lost')).expect(400);
      await owner
        .post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'out', 1000, 'lost', { unitCostSantim: 10 }))
        .expect(400);
    });

    it('refuses a unit of another product, and quantities finer than a thousandth of the base unit', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const a = await oil(owner, base);
      const b = await oil(owner, base);
      expect((await owner.post(`${base}/stock/movements`, opening(shopId, a.productId, b.carton, 1000)).expect(422)).body.code).toBe(
        'unit_not_found',
      );

      const tiny = { id: uuid(), key: 'gram', factorMilli: 1, isBase: false, sort: 2 };
      const product = await owner.get(`${base}/sync/products/changes`).expect(200);
      const current = product.body.changes.findLast((c: { entityId: string }) => c.entityId === a.productId).data;
      await owner
        .patch(`${base}/products/${a.productId}`, { units: [...current.units, tiny] })
        .set('If-Match', '1')
        .expect(200);
      const fine = await owner.post(`${base}/stock/movements`, adjust(shopId, a.productId, tiny.id, 'in', 1, 'found', { factorMilli: 1 })).expect(422);
      expect(fine.body.code).toBe('quantity_precision');
    });
  });

  describe('criterion 4: counts are differences', () => {
    it('records only differences, and a sale synced later still counts', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const oilA = await oil(owner, base);
      const oilB = await oil(owner, base);
      await owner.post(`${base}/stock/movements`, opening(shopId, oilA.productId, oilA.bottle, 20_000)).expect(201);
      await owner.post(`${base}/stock/movements`, opening(shopId, oilB.productId, oilB.bottle, 10_000)).expect(201);

      // Another phone took 2 bottles out before the count, but syncs after it.
      const late = adjust(shopId, oilA.productId, oilA.bottle, 'out', 2000, 'own_use');

      const count = {
        id: uuid(),
        locationId: shopId,
        scope: 'all',
        startedAt: at,
        finishedAt: at,
        lines: [
          // 1 carton and 6 bottles were counted as 18 bottles; the phone expected 20.
          { productId: oilA.productId, productUnitId: oilA.bottle, factorMilli: 1000, enteredMilli: 18_000, expectedMilli: 20_000 },
          { productId: oilB.productId, productUnitId: oilB.carton, factorMilli: 12_000, enteredMilli: 0, expectedMilli: 10_000 },
        ],
      };
      const res = await owner.post(`${base}/stock/counts`, count).expect(201);
      expect(res.body.movements.map((m: { quantityMilli: number }) => m.quantityMilli).sort()).toEqual([-10_000, -2000]);
      await owner.post(`${base}/stock/movements`, late).expect(201);

      expect(await balanceOf(owner, base, shopId, oilA.productId)).toMatchObject({ quantityMilli: 16_000 });
      expect(await balanceOf(owner, base, shopId, oilB.productId)).toMatchObject({ quantityMilli: 0 });

      // A retry answers the same count and changes nothing.
      const again = await owner.post(`${base}/stock/counts`, count).expect(200);
      expect(again.body.movements).toHaveLength(2);
      expect(await balanceOf(owner, base, shopId, oilA.productId)).toMatchObject({ quantityMilli: 16_000 });
    });

    it('refuses a product counted twice or unknown', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle } = await oil(owner, base);
      const line = { productId, productUnitId: bottle, factorMilli: 1000, enteredMilli: 1000, expectedMilli: 0 };
      const body = { id: uuid(), locationId: shopId, scope: 'picked', startedAt: at, finishedAt: at };
      expect((await owner.post(`${base}/stock/counts`, { ...body, lines: [line, line] }).expect(422)).body.code).toBe('duplicate_product');
      expect((await owner.post(`${base}/stock/counts`, { ...body, lines: [{ ...line, productId: uuid() }] }).expect(422)).body.code).toBe(
        'product_not_found',
      );
    });
  });

  describe('criterion 6: who may move stock where', () => {
    it('quarantines a cashier’s adjustment and a storekeeper’s count at another shop', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const otherShop = uuid();
      await owner.post(`${base}/locations`, { id: otherShop, kind: 'shop', name: 'Bole' }).expect(201);
      const { productId, bottle } = await oil(owner, base);
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
      const { person: keeper } = await join(owner, base, { locations: [{ locationId: shopId, role: 'storekeeper' }] });

      const held = await cashier.post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'out', 1000, 'lost')).expect(202);
      expect(held.body).toMatchObject({ status: 'quarantined', reason: 'permission_denied' });
      const count = {
        id: uuid(),
        locationId: otherShop,
        scope: 'all',
        startedAt: at,
        finishedAt: at,
        lines: [{ productId, productUnitId: bottle, factorMilli: 1000, enteredMilli: 1000, expectedMilli: 0 }],
      };
      expect((await keeper.post(`${base}/stock/counts`, count).expect(202)).body.reason).toBe('permission_denied');

      await keeper.post(`${base}/stock/movements`, opening(shopId, productId, bottle, 3000)).expect(201);
      expect((await owner.get(`${base}/sync/status`).expect(200)).body.quarantined).toBe(2);
      expect(await balanceOf(owner, base, otherShop, productId)).toBeUndefined();
    });

    it('shows history to people with stock.view at the location only', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const otherShop = uuid();
      await owner.post(`${base}/locations`, { id: otherShop, kind: 'shop', name: 'Bole' }).expect(201);
      const { productId, bottle } = await oil(owner, base);
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
      await owner.post(`${base}/stock/movements`, opening(shopId, productId, bottle, 3000)).expect(201);
      for (let i = 0; i < 3; i++)
        await owner.post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'out', 1000, 'damaged')).expect(201);

      const query = `${base}/stock/movements?locationId=${shopId}&productId=${productId}`;
      const page = await cashier.get(`${query}&limit=2`).expect(200);
      expect(page.body.movements.map((m: { kind: string }) => m.kind)).toEqual(['adjustment', 'adjustment']);
      expect(page.body.movements[0]).toMatchObject({ actorName: 'Almaz', quantityMilli: -1000 });
      // Each with the balance it left (§3.5), in the order the balance changed.
      expect(page.body.movements.map((m: { balanceMilli: number }) => m.balanceMilli)).toEqual([0, 1000]);
      const rest = await cashier.get(`${query}&limit=2&before=${page.body.next}`).expect(200);
      expect(rest.body.movements.map((m: { kind: string }) => m.kind)).toEqual(['adjustment', 'opening']);
      expect(rest.body.movements.map((m: { balanceMilli: number }) => m.balanceMilli)).toEqual([2000, 3000]);
      expect(rest.body.next).toBeNull();

      await cashier.get(`${base}/stock/movements?locationId=${otherShop}&productId=${productId}`).expect(403);
    });

    it('shows costs only to people with costs.view (§4.7)', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle } = await oil(owner, base);
      const { person: manager } = await join(owner, base, { locations: [{ locationId: shopId, role: 'manager' }] });
      const { person: trusted } = await join(owner, base, {
        locations: [{ locationId: shopId, role: 'cashier' }],
        overrides: [{ permission: 'costs.view', granted: true }],
      });
      const entered = opening(shopId, productId, bottle, 3000, { unitCostSantim: 8_500 });
      expect((await owner.post(`${base}/stock/movements`, entered).expect(201)).body.movement.unitCostSantim).toBe(8_500);

      const query = `${base}/stock/movements?locationId=${shopId}&productId=${productId}`;
      const cost = async (person: Session) => (await person.get(query).expect(200)).body.movements[0].unitCostSantim;
      expect(await cost(owner)).toBe(8_500);
      expect(await cost(trusted)).toBe(8_500);
      expect(await cost(manager)).toBeNull();
      // Nor by sending a movement's id again.
      const again = await manager.post(`${base}/stock/movements`, { ...entered, unitCostSantim: null }).expect(200);
      expect(again.body.movement.unitCostSantim).toBeNull();
    });

    it('sends balances only to phones of people with stock.view at the location (§5)', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle } = await oil(owner, base);
      const noStock = [{ permission: 'stock.view', granted: false }];
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }], overrides: noStock });
      const { person: manager } = await join(owner, base, { businessWideRole: 'manager', overrides: noStock });
      const { person: keeper } = await join(owner, base, { locations: [{ locationId: shopId, role: 'storekeeper' }] });
      await owner.post(`${base}/stock/movements`, opening(shopId, productId, bottle, 3000)).expect(201);

      expect(await balanceOf(keeper, base, shopId, productId)).toMatchObject({ quantityMilli: 3000 });
      expect(await balanceOf(cashier, base, shopId, productId)).toBeUndefined();
      expect(await balanceOf(manager, base, shopId, productId)).toBeUndefined();
      // The rest of the location's data still comes.
      expect((await cashier.get(`${base}/sync/locations/changes`).expect(200)).body.changes).not.toHaveLength(0);
    });
  });

  describe('criterion 8: a unit factor change rewrites nothing', () => {
    it('keeps movements and balances as they were', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle, carton } = await oil(owner, base);
      await owner.post(`${base}/stock/movements`, opening(shopId, productId, carton, 1000)).expect(201);
      await owner
        .patch(`${base}/products/${productId}`, {
          units: [
            { id: bottle, key: 'bottle', factorMilli: 1000, isBase: true },
            { id: carton, key: 'carton', factorMilli: 24_000, isBase: false, sort: 1 },
          ],
        })
        .set('If-Match', '1')
        .expect(200);
      const history = await owner.get(`${base}/stock/movements?locationId=${shopId}&productId=${productId}`).expect(200);
      expect(history.body.movements[0]).toMatchObject({ quantityMilli: 12_000, factorMilli: 12_000 });
      expect(await balanceOf(owner, base, shopId, productId)).toMatchObject({ quantityMilli: 12_000 });

      // Made on an offline phone when a carton was still 12: it stays 12 (ADR 0001 §8).
      const late = await owner.post(`${base}/stock/movements`, adjust(shopId, productId, carton, 'out', 1000, 'damaged')).expect(201);
      expect(late.body.movement).toMatchObject({ quantityMilli: -12_000, factorMilli: 12_000 });
      const count = {
        id: uuid(),
        locationId: shopId,
        scope: 'picked',
        startedAt: at,
        finishedAt: at,
        lines: [{ productId, productUnitId: carton, factorMilli: 12_000, enteredMilli: 1000, expectedMilli: 12_000 }],
      };
      expect((await owner.post(`${base}/stock/counts`, count).expect(201)).body.movements).toHaveLength(0);
      expect(await balanceOf(owner, base, shopId, productId)).toMatchObject({ quantityMilli: 0 });
    });

    it('takes a movement in a unit archived meanwhile, and refuses a base unit that isn’t 1', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { productId, bottle, carton } = await oil(owner, base);
      await owner
        .patch(`${base}/products/${productId}`, {
          units: [
            { id: bottle, key: 'bottle', factorMilli: 1000, isBase: true },
            { id: carton, key: 'carton', factorMilli: 12_000, isBase: false, sort: 1, archived: true },
          ],
        })
        .set('If-Match', '1')
        .expect(200);
      const res = await owner.post(`${base}/stock/movements`, adjust(shopId, productId, carton, 'in', 1000, 'found')).expect(201);
      expect(res.body.balance.quantityMilli).toBe(12_000);

      const wrong = await owner
        .post(`${base}/stock/movements`, adjust(shopId, productId, bottle, 'in', 1000, 'found', { factorMilli: 5000 }))
        .expect(422);
      expect(wrong.body.code).toBe('unit_factor');
    });
  });

  describe('criterion 7: balances equal the sum of movements', () => {
    it('holds for every product and location', async () => {
      const db = app.get(TenantDb);
      const rows = await db.anonymous(async (tx) => {
        // As the owner role: row-level security would hide every row, and the check would pass on nothing.
        await tx.execute(sql`reset role`);
        return tx.execute(sql`
          select count(*)::int as checked, count(*) filter (where x.quantity_milli <> x.total or x.version <> x.movements or x.quantity_milli <> x.last_balance)::int as wrong from (
            select b.location_id, b.product_id, b.quantity_milli, coalesce(sum(m.quantity_milli), 0) as total, b.version, count(m.id) as movements,
              (array_agg(m.balance_milli order by m.balance_version desc))[1] as last_balance
            from stock_balances b left join stock_movements m on m.location_id = b.location_id and m.product_id = b.product_id
            group by b.location_id, b.product_id, b.quantity_milli, b.version
          ) x`);
      });
      const [row] = (rows as unknown as { rows: { checked: number; wrong: number }[] }).rows;
      expect(row.wrong).toBe(0);
      expect(row.checked).toBeGreaterThan(5);
    });
  });
});
