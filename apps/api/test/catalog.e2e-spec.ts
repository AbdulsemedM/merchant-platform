import type { INestApplication } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { priceId } from '../src/catalog/master-data.js';
import { createTestApp, FakeMailer, randomPhone, type Session, signUp } from './helpers.js';

/** Slice 3 spec §10, on the server. */
describe('Catalog (e2e, real database)', () => {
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
      .post('/businesses', { id: businessId, name: 'Almaz Trading', type: 'wholesale', firstLocation: { id: shopId, name: 'Merkato shop' } })
      .expect(201);
    const base = `/businesses/${businessId}`;
    const levels = (await pull(owner, base, 'price-levels')).map((c) => c.data as { id: string; key: string });
    const retail = levels.find((l) => l.key === 'retail')!.id;
    const wholesale = levels.find((l) => l.key === 'wholesale')!.id;
    return { owner, businessId, shopId, base, retail, wholesale };
  }

  async function join(owner: Session, base: string, body: object) {
    const email = `staff-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Staff', ...body }).expect(201);
    const person = await signUp(app, mailer, email);
    await person.post(`/invitations/${invite.body.id}/accept`).expect(200);
    return person;
  }

  async function pull(person: Session, base: string, entity: string) {
    const res = await person.get(`${base}/sync/${entity}/changes?limit=500`).expect(200);
    return res.body.changes as { entityId: string; data: Record<string, unknown>; version: string }[];
  }

  /** Cooking oil: bottle (base) and a carton of 12. */
  function oil(over: object = {}) {
    const bottle = uuid();
    const carton = uuid();
    return {
      bottle,
      carton,
      body: {
        id: uuid(),
        name: 'ዘይት 1 ሊትር',
        units: [
          { id: bottle, key: 'bottle', factorMilli: 1000, isBase: true },
          { id: carton, key: 'carton', factorMilli: 12_000, isBase: false, sort: 1 },
        ],
        ...over,
      },
    };
  }

  const price = (unitId: string, levelId: string, priceSantim: number | null, locationId: string | null = null) => ({
    id: priceId(unitId, levelId, locationId),
    body: { productUnitId: unitId, priceLevelId: levelId, locationId, priceSantim },
  });

  describe('criterion 1: a product with units and prices, once, on every phone', () => {
    it('creates once per key and reaches another phone', async () => {
      const { owner, base, retail, wholesale } = await ownerWithBusiness();
      const { body, bottle, carton } = oil();
      const key = uuid();
      const first = await owner.post(`${base}/products`, body).set('Idempotency-Key', key).expect(201);
      const again = await owner.post(`${base}/products`, body).set('Idempotency-Key', key).expect(201);
      expect(again.body).toEqual(first.body);
      expect(first.headers.etag).toBe('"1"');
      expect(first.body.units.map((u: { key: string; factorMilli: number }) => [u.key, u.factorMilli])).toEqual([
        ['bottle', 1000],
        ['carton', 12_000],
      ]);

      for (const p of [price(bottle, retail, 9500), price(bottle, wholesale, 9200), price(carton, wholesale, 108_000)]) {
        await owner.put(`${base}/prices/${p.id}`, p.body).set('If-Match', '0').expect(201);
      }

      const manager = await join(owner, base, { businessWideRole: 'manager' });
      const products = await pull(manager, base, 'products');
      expect(products.map((c) => c.entityId)).toEqual([body.id]);
      const prices = await pull(manager, base, 'prices');
      expect(prices.map((c) => c.data.priceSantim as number).sort((a, b) => a - b)).toEqual([9200, 9500, 108_000]);
    });

    it('starts every business with Retail and Wholesale', async () => {
      const { owner, base } = await ownerWithBusiness();
      const levels = await pull(owner, base, 'price-levels');
      expect(levels.map((c) => [c.data.key, c.data.name, c.data.sort])).toEqual([
        ['retail', null, 0],
        ['wholesale', null, 1],
      ]);
    });
  });

  describe('criterion 2: units and factors', () => {
    it('audits a factor change, and the unit keeps its id', async () => {
      const { owner, base } = await ownerWithBusiness();
      const { body, carton } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const units = body.units.map((u) => (u.id === carton ? { ...u, factorMilli: 24_000 } : u));
      const res = await owner.patch(`${base}/products/${body.id}`, { units }).set('If-Match', '1').expect(200);
      expect(res.headers.etag).toBe('"2"');
      expect(res.body.units.find((u: { id: string }) => u.id === carton).factorMilli).toBe(24_000);

      const page = await owner.get(`${base}/audit?entity=product`).expect(200);
      const [update] = page.body.items;
      expect(update.action).toBe('product.update');
      expect(update.before.units[1]).toMatchObject({ id: carton, factorMilli: 12_000 });
      expect(update.after.units[1]).toMatchObject({ id: carton, factorMilli: 24_000 });
    });

    it('keeps the base unit the base, at 1000, and never archived', async () => {
      const { owner, base } = await ownerWithBusiness();
      const { body, bottle, carton } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const path = `${base}/products/${body.id}`;
      const rule = async (units: object[]) => (await owner.patch(path, { units }).expect(422)).body.details.rule;

      expect(await rule(body.units.map((u) => (u.id === bottle ? { ...u, archived: true } : u)))).toBe('base_archived');
      expect(await rule(body.units.map((u) => (u.id === bottle ? { ...u, factorMilli: 500 } : u)))).toBe('base_factor');
      expect(await rule([body.units[0]])).toBe('unit_missing');
      expect(
        await rule([
          { ...body.units[0], isBase: false, factorMilli: 83 },
          { ...body.units[1], id: carton, isBase: true, factorMilli: 1000 },
        ]),
      ).toBe('base_changed');
      expect((await owner.post(`${base}/products`, oil({ units: [{ id: uuid(), key: 'carton', factorMilli: 12_000, isBase: false }] }).body).expect(422)).body.details.rule).toBe('one_base_unit');
    });

    it('adds and archives units, and refuses a duplicate name', async () => {
      const { owner, base } = await ownerWithBusiness();
      const { body, carton } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const path = `${base}/products/${body.id}`;
      const pack = { id: uuid(), key: null, name: 'ፓኮ', factorMilli: 6000, isBase: false, sort: 2 };
      const units = [...body.units.map((u) => (u.id === carton ? { ...u, archived: true } : u)), pack];
      const res = await owner.patch(path, { units }).expect(200);
      expect(res.body.units.map((u: { archived: boolean }) => u.archived)).toEqual([false, true, false]);

      const dup = { id: uuid(), key: 'bottle', factorMilli: 2000, isBase: false };
      expect((await owner.patch(path, { units: [...units, dup] }).expect(422)).body.details.rule).toBe('duplicate_unit');
    });
  });

  describe('criterion 3: who may change what', () => {
    it('lets a manager without products.manage change prices but not products', async () => {
      const { owner, base, retail } = await ownerWithBusiness();
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const manager = await join(owner, base, { businessWideRole: 'manager', overrides: [{ permission: 'products.manage', granted: false }] });

      const denied = await manager.post(`${base}/products`, oil().body).expect(403);
      expect(denied.body).toMatchObject({ code: 'permission_denied', details: { permission: 'products.manage' } });
      const p = price(bottle, retail, 9500);
      await manager.put(`${base}/prices/${p.id}`, p.body).expect(201);
    });

    it('lets a storekeeper given products.manage add products', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const keeper = await join(owner, base, {
        locations: [{ locationId: shopId, role: 'storekeeper' }],
        overrides: [{ permission: 'products.manage', granted: true }],
      });
      await keeper.post(`${base}/products`, oil().body).expect(201);
    });

    it('lets a cashier see products and prices but change neither', async () => {
      const { owner, base, shopId, retail } = await ownerWithBusiness();
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const p = price(bottle, retail, 9500);
      await owner.put(`${base}/prices/${p.id}`, p.body).expect(201);
      const cashier = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });

      expect(await pull(cashier, base, 'products')).toHaveLength(1);
      expect(await pull(cashier, base, 'prices')).toHaveLength(1);
      await cashier.patch(`${base}/products/${body.id}`, { name: 'x' }).expect(403);
      await cashier.put(`${base}/prices/${p.id}`, { ...p.body, priceSantim: 1 }).expect(403);
      await cashier.post(`${base}/price-levels`, { id: uuid(), name: 'Special' }).expect(403);
    });
  });

  describe('criteria 4 and 5: price conflicts', () => {
    it('refuses a stale price edit with the current price', async () => {
      const { owner, base, retail } = await ownerWithBusiness();
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const p = price(bottle, retail, 9500);
      await owner.put(`${base}/prices/${p.id}`, p.body).set('If-Match', '0').expect(201);
      await owner.put(`${base}/prices/${p.id}`, { ...p.body, priceSantim: 9900 }).set('If-Match', '1').expect(200);

      const stale = await owner.put(`${base}/prices/${p.id}`, { ...p.body, priceSantim: 9700 }).set('If-Match', '1').expect(412);
      expect(stale.body).toMatchObject({ code: 'version_conflict', details: { currentVersion: 2, current: { priceSantim: 9900 } } });
    });

    it('gives two phones that set the same price offline one record; the second is told', async () => {
      const { owner, base, retail } = await ownerWithBusiness();
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const manager = await join(owner, base, { businessWideRole: 'manager' });
      const p = price(bottle, retail, 9500);

      const answers = await Promise.all([
        owner.put(`${base}/prices/${p.id}`, p.body).set('If-Match', '0').set('Idempotency-Key', uuid()),
        manager.put(`${base}/prices/${p.id}`, { ...p.body, priceSantim: 9600 }).set('If-Match', '0').set('Idempotency-Key', uuid()),
      ]);
      expect(answers.map((a) => a.status).sort((a, b) => a - b)).toEqual([201, 412]);
      const prices = await pull(owner, base, 'prices');
      expect(new Set(prices.map((c) => c.entityId))).toEqual(new Set([p.id]));
    });

    it('clears a price without deleting it, and refuses an id not derived from its scope', async () => {
      const { owner, base, retail, wholesale } = await ownerWithBusiness();
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const p = price(bottle, retail, 9500);
      await owner.put(`${base}/prices/${p.id}`, p.body).expect(201);
      const cleared = await owner.put(`${base}/prices/${p.id}`, { ...p.body, priceSantim: null }).expect(200);
      expect(cleared.body).toMatchObject({ priceSantim: null, version: 2 });

      const wrong = await owner.put(`${base}/prices/${p.id}`, { ...p.body, priceLevelId: wholesale }).expect(422);
      expect(wrong.body.code).toBe('price_id_mismatch');
    });

    it('refuses a price in santim with a fraction', async () => {
      const { owner, base, retail } = await ownerWithBusiness();
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const p = price(bottle, retail, 95.5);
      await owner.put(`${base}/prices/${p.id}`, p.body).expect(400);
    });
  });

  describe('criteria 10 and 11: prices by location', () => {
    it('sends a location price only to phones that may see the location', async () => {
      const { owner, base, shopId, retail } = await ownerWithBusiness();
      const warehouseId = uuid();
      await owner.post(`${base}/locations`, { id: warehouseId, kind: 'warehouse', name: 'Piassa store' }).expect(201);
      await owner.patch(base, { pricesPerLocation: true }).expect(200);
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const business = price(bottle, retail, 9500);
      const atWarehouse = price(bottle, retail, 9000, warehouseId);
      await owner.put(`${base}/prices/${business.id}`, business.body).expect(201);
      await owner.put(`${base}/prices/${atWarehouse.id}`, atWarehouse.body).expect(201);

      const cashier = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
      expect((await pull(cashier, base, 'prices')).map((c) => c.entityId)).toEqual([business.id]);
      expect((await pull(owner, base, 'prices')).map((c) => c.entityId)).toEqual([business.id, atWarehouse.id]);
    });

    it("lets a shop manager change that shop's prices only (slice 1 criterion 4)", async () => {
      const { owner, base, shopId, retail } = await ownerWithBusiness();
      const otherShop = uuid();
      await owner.post(`${base}/locations`, { id: otherShop, kind: 'shop', name: 'Bole shop' }).expect(201);
      const { body, bottle } = oil();
      await owner.post(`${base}/products`, body).expect(201);
      const manager = await join(owner, base, { locations: [{ locationId: shopId, role: 'manager' }] });

      const own = price(bottle, retail, 9800, shopId);
      await manager.put(`${base}/prices/${own.id}`, own.body).expect(201);
      const other = price(bottle, retail, 9800, otherShop);
      const denied = await manager.put(`${base}/prices/${other.id}`, other.body).expect(403);
      expect(denied.body).toMatchObject({ code: 'permission_denied', details: { locationId: otherShop } });
      const everywhere = price(bottle, retail, 9800);
      await manager.put(`${base}/prices/${everywhere.id}`, everywhere.body).expect(403);
    });
  });

  describe('criterion 12: tax', () => {
    it('stores the tax with the business and pulls it to every phone', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const res = await owner.patch(base, { tax: { name: 'VAT', rateBp: 1500, included: true } }).expect(200);
      expect(res.body).toMatchObject({ pricesPerLocation: false, tax: { name: 'VAT', rateBp: 1500, included: true } });
      await owner.patch(base, { tax: { name: 'VAT', rateBp: 10_001, included: true } }).expect(400);

      const cashier = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
      const [business] = (await pull(cashier, base, 'business')).slice(-1);
      expect(business.data.tax).toEqual({ name: 'VAT', rateBp: 1500, included: true });

      const off = await owner.patch(base, { tax: null }).expect(200);
      expect(off.body.tax).toBeNull();
      await cashier.patch(base, { tax: null }).expect(403);
    });

    it('marks a product tax exempt', async () => {
      const { owner, base } = await ownerWithBusiness();
      const res = await owner.post(`${base}/products`, oil({ taxExempt: true }).body).expect(201);
      expect(res.body.taxExempt).toBe(true);
    });
  });

  describe('codes, categories, price levels, archiving', () => {
    it('refuses a code used by another active product, and frees it on archive', async () => {
      const { owner, base } = await ownerWithBusiness();
      const first = oil({ code: 'oil-1' }).body;
      const created = await owner.post(`${base}/products`, first).expect(201);
      expect(created.body.code).toBe('OIL-1');
      const taken = await owner.post(`${base}/products`, oil({ code: 'OIL-1' }).body).expect(422);
      expect(taken.body.code).toBe('product_code_taken');

      await owner.patch(`${base}/products/${first.id}`, { archived: true }).expect(200);
      await owner.post(`${base}/products`, oil({ code: 'OIL-1' }).body).expect(201);
      // The archived product is still pulled: history refers to it (criterion 9).
      const products = await pull(owner, base, 'products');
      expect(products.findLast((c) => c.entityId === first.id)?.data.archived).toBe(true);
    });

    it('files a product under a category, and refuses an unknown one', async () => {
      const { owner, base } = await ownerWithBusiness();
      const categoryId = uuid();
      await owner.post(`${base}/categories`, { id: categoryId, name: 'ዘይት' }).expect(201);
      await owner.post(`${base}/products`, oil({ categoryId }).body).expect(201);
      const missing = await owner.post(`${base}/products`, oil({ categoryId: uuid() }).body).expect(422);
      expect(missing.body.code).toBe('category_not_found');
      await owner.patch(`${base}/categories/${categoryId}`, { name: 'ዘይቶች' }).set('If-Match', '1').expect(200);
      await owner.patch(`${base}/categories/${categoryId}`, { name: 'x' }).set('If-Match', '1').expect(412);
    });

    it('limits active price levels to five and keeps at least one', async () => {
      const { owner, base, retail, wholesale } = await ownerWithBusiness();
      for (const name of ['Special', 'Hotel', 'Agent']) await owner.post(`${base}/price-levels`, { id: uuid(), name }).expect(201);
      const sixth = await owner.post(`${base}/price-levels`, { id: uuid(), name: 'Sixth' }).expect(422);
      expect(sixth.body).toMatchObject({ code: 'price_level_limit', details: { max: 5 } });

      const renamed = await owner.patch(`${base}/price-levels/${retail}`, { name: 'ችርቻሮ' }).expect(200);
      expect(renamed.body).toMatchObject({ key: null, name: 'ችርቻሮ' });

      const levels = (await pull(owner, base, 'price-levels')).map((c) => c.entityId);
      for (const id of new Set(levels)) if (id !== wholesale) await owner.patch(`${base}/price-levels/${id}`, { archived: true }).expect(200);
      const last = await owner.patch(`${base}/price-levels/${wholesale}`, { archived: true }).expect(422);
      expect(last.body.code).toBe('last_price_level');
    });
  });
});
