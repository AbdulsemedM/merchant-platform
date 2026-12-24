import type { INestApplication } from '@nestjs/common';
import { eq, sql } from 'drizzle-orm';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { pgErrorCode } from '../src/database/errors.js';
import { quarantinedCommands } from '../src/database/schema.js';
import { TenantDb } from '../src/database/tenant-db.js';
import { returnAmounts, saleAmounts } from '../src/sales/sale-math.js';
import { priceId } from '../src/catalog/master-data.js';
import { balanceId } from '../src/stock/ledger.js';
import { createTestApp, FakeMailer, randomPhone, type Session, signUp } from './helpers.js';

interface Line {
  id: string;
  productId: string;
  quantityMilli: number;
  totalSantim: number;
  taxSantim: number;
}

/** Slice 5 spec §10, the API side. */
describe('Sales (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();
  const at = '2026-12-24T09:00:00.000Z';

  beforeAll(async () => {
    app = await createTestApp(mailer);
  });
  afterAll(async () => {
    await app.close();
  });

  /** An owner, a shop, and cooking oil: 95 birr a bottle, 1,080 a carton of 12; 100 bottles in stock. */
  async function shopWithOil() {
    const owner = await signUp(app, mailer);
    await owner.patch('/me', { name: 'Almaz', phone: randomPhone() }).expect(200);
    const [businessId, shopId, productId, bottle, carton] = [uuid(), uuid(), uuid(), uuid(), uuid()];
    await owner
      .post('/businesses', { id: businessId, name: 'Almaz Trading', type: 'wholesale', firstLocation: { id: shopId, name: 'Merkato shop' } })
      .expect(201);
    const base = `/businesses/${businessId}`;
    await owner
      .post(`${base}/products`, {
        id: productId,
        name: 'ዘይት 1 ሊትር',
        units: [
          { id: bottle, key: 'bottle', factorMilli: 1000, isBase: true },
          { id: carton, key: 'carton', factorMilli: 12_000, isBase: false, sort: 1 },
        ],
      })
      .expect(201);
    const levels = await owner.get(`${base}/sync/price-levels/changes`).expect(200);
    const levelId = levels.body.changes.find((c: { data: { key: string } }) => c.data.key === 'retail').entityId as string;
    await setPrice(owner, base, bottle, levelId, 9_500);
    await setPrice(owner, base, carton, levelId, 108_000);
    await owner
      .post(`${base}/stock/movements`, {
        id: uuid(),
        locationId: shopId,
        productId,
        kind: 'opening',
        productUnitId: bottle,
        factorMilli: 1000,
        enteredMilli: 100_000,
        occurredAt: at,
      })
      .expect(201);
    return { owner, businessId, shopId, base, productId, bottle, carton, levelId };
  }
  type Shop = Awaited<ReturnType<typeof shopWithOil>>;

  const setPrice = (person: Session, base: string, productUnitId: string, priceLevelId: string, priceSantim: number) =>
    person.put(`${base}/prices/${priceId(productUnitId, priceLevelId, null)}`, { productUnitId, priceLevelId, locationId: null, priceSantim });

  async function join(owner: Session, base: string, body: object) {
    const email = `staff-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Staff', ...body }).expect(201);
    const person = await signUp(app, mailer, email);
    await person.patch('/me', { name: 'Kebede', phone: randomPhone() }).expect(200);
    await person.post(`/invitations/${invite.body.id}/accept`).expect(200);
    return { person, memberId: invite.body.id as string };
  }

  let counter = 0;
  const nextNumber = (device = 'D01') => `ME-${device}-${String(++counter).padStart(6, '0')}`;

  /** What a phone sends for a completed sale: its amounts worked out, paid in cash. */
  function sale(
    shop: Shop,
    lines: { unit?: 'bottle' | 'carton'; quantityMilli: number; priceSantim?: number; listPriceSantim?: number | null; taxRateBp?: number }[],
    over: { discountSantim?: number; taxIncluded?: boolean; taxName?: string | null } & Record<string, unknown> = {},
  ) {
    const { discountSantim = 0, taxIncluded = true, taxName = null, ...rest } = over;
    const full = lines.map((l) => {
      const unit = l.unit ?? 'bottle';
      const list = l.listPriceSantim === undefined ? (unit === 'bottle' ? 9_500 : 108_000) : l.listPriceSantim;
      return {
        id: uuid(),
        productId: shop.productId,
        productName: 'ዘይት 1 ሊትር',
        productUnitId: shop[unit],
        unitKey: unit as string,
        unitName: null,
        factorMilli: unit === 'bottle' ? 1000 : 12_000,
        quantityMilli: l.quantityMilli,
        listPriceSantim: list,
        priceSantim: l.priceSantim ?? list ?? 0,
        taxRateBp: l.taxRateBp ?? 0,
      };
    });
    const amounts = saleAmounts({ lines: full, discountSantim, taxIncluded })!;
    return {
      id: uuid(),
      locationId: shop.shopId,
      number: nextNumber(),
      priceLevelId: shop.levelId,
      taxName,
      taxIncluded,
      discountSantim,
      taxSantim: amounts.taxSantim,
      totalSantim: amounts.totalSantim,
      lines: full.map((l, i) => ({ ...l, ...amounts.lines[i] })),
      payments: [{ id: uuid(), method: 'cash', amountSantim: amounts.totalSantim, tenderedSantim: amounts.totalSantim }] as object[],
      occurredAt: at,
      ...rest,
    };
  }

  /** What a phone sends for a return, `before` being what it knows was returned of the line. */
  function giveBack(
    sold: { id: string; locationId: string },
    line: Line,
    quantityMilli: number,
    before = { quantityMilli: 0, totalSantim: 0, taxSantim: 0 },
    over: object = {},
  ) {
    const amounts = returnAmounts(line, before, quantityMilli);
    return {
      id: uuid(),
      saleId: sold.id,
      locationId: sold.locationId,
      number: nextNumber(),
      reason: 'Wrong size',
      ...amounts,
      lines: [{ id: uuid(), saleLineId: line.id, quantityMilli, restock: true, ...amounts }],
      payments: amounts.totalSantim ? [{ id: uuid(), method: 'cash', amountSantim: amounts.totalSantim }] : [],
      occurredAt: at,
      ...over,
    };
  }

  async function stockOf(shop: Shop) {
    const page = await shop.owner.get(`${shop.base}/sync/stock-balances/changes?limit=500`).expect(200);
    return page.body.changes.findLast((c: { entityId: string }) => c.entityId === balanceId(shop.shopId, shop.productId))?.data.quantityMilli as number;
  }

  describe('criteria 1, 2 and 4: a sale is recorded once, with its stock and payments', () => {
    it('takes cartons and bottles off the stock and answers what the phone needs', async () => {
      const shop = await shopWithOil();
      const body = sale(shop, [{ unit: 'carton', quantityMilli: 2000 }, { quantityMilli: 3000 }]);
      const res = await shop.owner.post(`${shop.base}/sales`, body).set('Idempotency-Key', body.id).expect(201);
      expect(res.body.sale).toMatchObject({ number: body.number, totalSantim: 244_500, numberRepeated: false, actorName: 'Almaz', returns: [] });
      expect(res.body.sale.lines.map((l: { serverPriceSantim: number | null }) => l.serverPriceSantim)).toEqual([null, null]);
      expect(res.body.sale.payments).toMatchObject([{ method: 'cash', amountSantim: 244_500 }]);
      // Two lines of one product: two movements, found by their lines' ids, and one balance.
      expect(res.body.movements.map((m: { id: string }) => m.id).sort()).toEqual(body.lines.map((l) => l.id).sort());
      expect(res.body.movements.map((m: { kind: string }) => m.kind)).toEqual(['sale', 'sale']);
      expect(res.body.balances).toMatchObject([{ quantityMilli: 73_000, version: 3 }]);

      // The answer was lost: the phone sends it again, with its key and then without.
      const replay = await shop.owner.post(`${shop.base}/sales`, body).set('Idempotency-Key', body.id).expect(201);
      expect(replay.headers['idempotent-replayed']).toBe('true');
      await shop.owner.post(`${shop.base}/sales`, body).expect(200);
      expect(await stockOf(shop)).toBe(73_000);
    });

    it('records two at once with the same id a single time', async () => {
      const shop = await shopWithOil();
      const body = sale(shop, [{ quantityMilli: 1000 }]);
      const send = () => shop.owner.post(`${shop.base}/sales`, body).set('Idempotency-Key', body.id);
      const answers = await Promise.all([send(), send(), send()]);
      expect(answers.map((a) => a.status)).toEqual([201, 201, 201]);
      expect(await stockOf(shop)).toBe(99_000);
    });

    it('keeps a discount, a tax added on top and two payment methods to the santim', async () => {
      const shop = await shopWithOil();
      const body = sale(
        shop,
        [{ unit: 'carton', quantityMilli: 500, taxRateBp: 1500 }, { quantityMilli: 1333, taxRateBp: 1500 }, { quantityMilli: 1000 }],
        { discountSantim: 777, taxIncluded: false, taxName: 'VAT' },
      );
      body.payments = [
        { id: uuid(), method: 'telebirr', amountSantim: 50_000, reference: 'TX-1' },
        { id: uuid(), method: 'cash', amountSantim: body.totalSantim - 50_000, tenderedSantim: 100_000 },
      ];
      const res = await shop.owner.post(`${shop.base}/sales`, body).expect(201);
      expect(res.body.sale).toMatchObject({ totalSantim: body.totalSantim, taxSantim: body.taxSantim, discountSantim: 777, taxName: 'VAT' });
      expect(res.body.sale.payments).toHaveLength(2);
    });

    it('refuses amounts that do not add up, and changes nothing', async () => {
      const shop = await shopWithOil();
      const good = sale(shop, [{ quantityMilli: 2000 }]);
      const code = async (body: object) => (await shop.owner.post(`${shop.base}/sales`, body).expect(422)).body;
      expect(await code({ ...good, totalSantim: 18_999 })).toMatchObject({ code: 'sale_math', details: { field: 'totalSantim' } });
      expect(await code({ ...good, lines: [{ ...good.lines[0], amountSantim: 1 }] })).toMatchObject({
        code: 'sale_math',
        details: { field: 'lines.0.amountSantim', expected: 19_000 },
      });
      expect((await code({ ...good, payments: [{ id: uuid(), method: 'cash', amountSantim: 18_000 }] })).code).toBe('payments_mismatch');
      expect((await code({ ...good, payments: [] })).code).toBe('payments_mismatch');
      expect(await stockOf(shop)).toBe(100_000);
    });
  });

  describe('criterion 3: a sale made offline is recorded as it was made', () => {
    it('after the price, the factor, the product and the shop changed', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const body = sale(shop, [{ unit: 'carton', quantityMilli: 1000 }]);

      await setPrice(owner, base, shop.carton, shop.levelId, 120_000).set('If-Match', '1').expect(200);
      await owner
        .patch(`${base}/products/${shop.productId}`, {
          archived: true,
          units: [
            { id: shop.bottle, key: 'bottle', factorMilli: 1000, isBase: true },
            { id: shop.carton, key: 'carton', factorMilli: 24_000, isBase: false, sort: 1, archived: true },
          ],
        })
        .set('If-Match', '1')
        .expect(200);
      await owner.patch(`${base}/locations/${shop.shopId}`, { canSell: false }).expect(200);

      const res = await owner.post(`${base}/sales`, body).expect(201);
      expect(res.body.sale.lines[0]).toMatchObject({
        factorMilli: 12_000,
        listPriceSantim: 108_000,
        priceSantim: 108_000,
        // The owner can see it was sold on an old price (§4.3).
        serverPriceSantim: 120_000,
      });
      expect(await stockOf(shop)).toBe(88_000);
    });

    it('lets the stock go below zero, and refuses another business’s product', async () => {
      const [shop, other] = [await shopWithOil(), await shopWithOil()];
      await shop.owner.post(`${shop.base}/sales`, sale(shop, [{ unit: 'carton', quantityMilli: 9000 }])).expect(201);
      expect(await stockOf(shop)).toBe(-8000);
      const foreign = sale({ ...shop, productId: other.productId, bottle: other.bottle }, [{ quantityMilli: 1000 }]);
      expect((await shop.owner.post(`${shop.base}/sales`, foreign).expect(422)).body.code).toBe('product_not_found');
    });
  });

  describe('criteria 5 and 6: numbers', () => {
    it('tells the phone where its counter was, held-back sales included, and records a repeated number', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const { person: keeper } = await join(owner, base, { locations: [{ locationId: shop.shopId, role: 'storekeeper' }] });
      const last = async (who: Session) => (await who.get(`${base}/access`).expect(200)).body.lastNumber as number;
      expect(await last(owner)).toBe(0);

      const first = sale(shop, [{ quantityMilli: 1000 }], { number: 'ME-D01-000041' });
      await owner.post(`${base}/sales`, first).expect(201);
      expect(await last(owner)).toBe(41);
      const twin = await owner.post(`${base}/sales`, sale(shop, [{ quantityMilli: 1000 }], { number: 'ME-D01-000041' })).expect(201);
      expect(twin.body.sale.numberRepeated).toBe(true);
      expect(await stockOf(shop)).toBe(98_000);

      // A storekeeper may not sell: held back, but the number is used.
      await keeper.post(`${base}/sales`, sale(shop, [{ quantityMilli: 1000 }], { number: 'ME-D02-000007' })).expect(202);
      expect(await last(keeper)).toBe(7);
      expect(await last(owner)).toBe(41);
    });

    it('fixes a location’s code once a sale used it', async () => {
      const shop = await shopWithOil();
      const path = `${shop.base}/locations/${shop.shopId}`;
      await shop.owner.patch(path, { code: 'MK1' }).expect(200);
      await shop.owner.post(`${shop.base}/sales`, sale(shop, [{ quantityMilli: 1000 }])).expect(201);
      expect((await shop.owner.patch(path, { code: 'MK2' }).expect(422)).body.code).toBe('location_code_used');
      await shop.owner.patch(path, { code: 'MK1', name: 'Merkato' }).expect(200);
    });
  });

  describe('criterion 7: discounts and changed prices need sales.discount', () => {
    it('quarantines the whole sale without it, and lets anyone type a price where none is set', async () => {
      const shop = await shopWithOil();
      const { person: cashier } = await join(shop.owner, shop.base, { locations: [{ locationId: shop.shopId, role: 'cashier' }] });
      const { person: trusted } = await join(shop.owner, shop.base, {
        locations: [{ locationId: shop.shopId, role: 'cashier' }],
        overrides: [{ permission: 'sales.discount', granted: true }],
      });
      const lower = () => sale(shop, [{ quantityMilli: 1000, priceSantim: 9_000 }]);
      const discount = () => sale(shop, [{ quantityMilli: 1000 }], { discountSantim: 500 });

      for (const body of [lower(), discount()]) {
        expect((await cashier.post(`${shop.base}/sales`, body).expect(202)).body).toMatchObject({ status: 'quarantined', reason: 'permission_denied' });
      }
      expect(await stockOf(shop)).toBe(100_000);
      expect((await shop.owner.get(`${shop.base}/sales?locationId=${shop.shopId}`).expect(200)).body.sales).toEqual([]);

      await cashier.post(`${shop.base}/sales`, sale(shop, [{ quantityMilli: 1000, listPriceSantim: null, priceSantim: 8_000 }])).expect(201);
      await trusted.post(`${shop.base}/sales`, lower()).expect(201);
      await trusted.post(`${shop.base}/sales`, discount()).expect(201);
      expect(await stockOf(shop)).toBe(97_000);
    });
  });

  describe('criterion 8: the owner reviews what was held back', () => {
    interface HeldCommand {
      id: string;
      entity: string;
      entityId: string;
    }
    const waiting = async (shop: Shop) => (await shop.owner.get(`${shop.base}/quarantine`).expect(200)).body as { commands: HeldCommand[]; total: number };
    const heldId = async (shop: Shop, entityId: string) => (await waiting(shop)).commands.find((c) => c.entityId === entityId)!.id;
    const review = (shop: Shop, id: string, decision: 'accept' | 'dismiss', note?: string) =>
      shop.owner.post(`${shop.base}/quarantine/${id}/review`, { decision, note });
    const cashierOf = (shop: Shop) => join(shop.owner, shop.base, { locations: [{ locationId: shop.shopId, role: 'cashier' }] });

    it('accepts a sale with the cashier, phone and time it was made', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const { person: cashier } = await cashierOf(shop);
      const body = sale(shop, [{ quantityMilli: 2000 }], { discountSantim: 500, occurredAt: '2026-12-23T15:30:00.000Z' });
      await cashier.post(`${base}/sales`, body).expect(202);
      expect(await waiting(shop)).toMatchObject({
        total: 1,
        commands: [
          {
            entity: 'sales',
            entityId: body.id,
            body: { number: body.number, totalSantim: 18_500 },
            reason: 'permission_denied',
            details: { permission: 'sales.discount' },
            actorUserId: cashier.userId,
            actorName: 'Kebede',
            occurredAt: '2026-12-23T15:30:00.000Z',
          },
        ],
      });

      const id = await heldId(shop, body.id);
      expect((await review(shop, id, 'accept').expect(200)).body).toEqual({ id, decision: 'accept', alsoReviewed: [] });
      const made = (await owner.get(`${base}/sales/${body.id}`).expect(200)).body;
      expect(made).toMatchObject({ number: body.number, actorName: 'Kebede', occurredAt: '2026-12-23T15:30:00.000Z', totalSantim: 18_500 });
      expect(await stockOf(shop)).toBe(98_000);
      const history = await owner.get(`${base}/stock/movements?locationId=${shop.shopId}&productId=${shop.productId}`).expect(200);
      expect(history.body.movements[0]).toMatchObject({ kind: 'sale', actorUserId: cashier.userId, deviceId: cashier.deviceId });

      // Once: a second review changes nothing, and the phone's retry finds the sale recorded or its first answer.
      expect((await review(shop, id, 'accept').expect(422)).body).toMatchObject({ code: 'already_reviewed', details: { decision: 'accept' } });
      expect((await review(shop, id, 'dismiss', 'Late').expect(422)).body.code).toBe('already_reviewed');
      expect(await stockOf(shop)).toBe(98_000);
      expect(await waiting(shop)).toEqual({ commands: [], total: 0 });
      expect((await owner.get(`${base}/sync/status`).expect(200)).body.quarantined).toBe(0);
    });

    it('accepts one time when two reviews arrive at once', async () => {
      const shop = await shopWithOil();
      const { person: cashier } = await cashierOf(shop);
      const body = sale(shop, [{ quantityMilli: 1000 }], { discountSantim: 500 });
      await cashier.post(`${shop.base}/sales`, body).expect(202);
      const id = await heldId(shop, body.id);
      const answers = await Promise.all([review(shop, id, 'accept'), review(shop, id, 'dismiss', 'No'), review(shop, id, 'accept')]);
      expect(answers.map((a) => a.status).toSorted((a, b) => a - b)).toEqual([200, 422, 422]);
    });

    it('dismisses with a reason: nothing changes, and it stays in the log', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const { person: cashier } = await cashierOf(shop);
      const body = sale(shop, [{ quantityMilli: 1000 }], { discountSantim: 500 });
      await cashier.post(`${base}/sales`, body).expect(202);
      const id = await heldId(shop, body.id);
      await review(shop, id, 'dismiss').expect(400);
      await review(shop, id, 'dismiss', 'It was a test').expect(200);

      await owner.get(`${base}/sales/${body.id}`).expect(404);
      expect(await stockOf(shop)).toBe(100_000);
      const ctx = { businessId: shop.businessId, userId: owner.userId, email: owner.email };
      const [row] = await app.get(TenantDb).inBusiness(ctx, (tx) => tx.select().from(quarantinedCommands).where(eq(quarantinedCommands.id, id)));
      expect(row).toMatchObject({ decision: 'dismiss', reviewNote: 'It was a test', reviewedBy: owner.userId, body: { number: body.number } });
    });

    it('reviews a sale and the returns that waited for it together', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const { person: cashier } = await cashierOf(shop);
      const body = sale(shop, [{ quantityMilli: 3000 }], { discountSantim: 300 });
      await cashier.post(`${base}/sales`, body).expect(202);
      const back = giveBack(body, body.lines[0], 2000);
      const again = giveBack(body, body.lines[0], 2000);
      for (const r of [back, again]) {
        expect((await owner.post(`${base}/sale-returns`, r).expect(202)).body.reason).toBe('sale_quarantined');
      }
      // A return can't be recorded before its sale.
      expect((await review(shop, await heldId(shop, back.id), 'accept').expect(422)).body.code).toBe('sale_not_found');

      const accepted = await review(shop, await heldId(shop, body.id), 'accept').expect(200);
      expect(accepted.body.alsoReviewed).toHaveLength(1);
      expect(await stockOf(shop)).toBe(99_000);
      // The second gives back more than was sold: it waits for its own decision, and can be accepted.
      const left = await waiting(shop);
      expect(left.commands).toMatchObject([{ entityId: again.id, reason: 'return_exceeds_sale' }]);
      await review(shop, left.commands[0].id, 'accept').expect(200);
      expect((await owner.get(`${base}/sales/${body.id}`).expect(200)).body.returns).toHaveLength(2);
      expect(await stockOf(shop)).toBe(101_000);

      const dropped = sale(shop, [{ quantityMilli: 1000 }], { discountSantim: 300 });
      await cashier.post(`${base}/sales`, dropped).expect(202);
      await owner.post(`${base}/sale-returns`, giveBack(dropped, dropped.lines[0], 1000)).expect(202);
      expect((await review(shop, await heldId(shop, dropped.id), 'dismiss', 'Never happened').expect(200)).body.alsoReviewed).toHaveLength(1);
      expect((await waiting(shop)).total).toBe(0);
      expect(await stockOf(shop)).toBe(101_000);
    });

    it('accepts a stock adjustment and a count, and leaves a refused command waiting', async () => {
      const shop = await shopWithOil();
      const { person: cashier } = await cashierOf(shop);
      const { base, shopId: locationId, productId, bottle: productUnitId } = shop;
      const line = { productId, productUnitId, factorMilli: 1000 };
      const lost = { id: uuid(), locationId, ...line, kind: 'adjustment', direction: 'out', reason: 'lost', enteredMilli: 5000, occurredAt: at };
      const count = { id: uuid(), locationId, scope: 'all', startedAt: at, finishedAt: at, lines: [{ ...line, enteredMilli: 96_000, expectedMilli: 95_000 }] };
      const opening = { id: uuid(), locationId, ...line, kind: 'opening', enteredMilli: 1000, occurredAt: at };
      await cashier.post(`${base}/stock/movements`, lost).expect(202);
      await cashier.post(`${base}/stock/counts`, count).expect(202);
      await cashier.post(`${base}/stock/movements`, opening).expect(202);

      await review(shop, await heldId(shop, lost.id), 'accept').expect(200);
      await review(shop, await heldId(shop, count.id), 'accept').expect(200);
      expect(await stockOf(shop)).toBe(96_000);
      expect((await review(shop, await heldId(shop, opening.id), 'accept').expect(409)).body.code).toBe('opening_exists');
      expect((await waiting(shop)).total).toBe(1);
      await review(shop, await heldId(shop, opening.id), 'dismiss', 'Already entered').expect(200);
      expect(await stockOf(shop)).toBe(96_000);
    });

    it('is for owners of the business only', async () => {
      const shop = await shopWithOil();
      const other = await shopWithOil();
      const { base } = shop;
      const { person: manager } = await join(shop.owner, base, { businessWideRole: 'manager' });
      const { person: cashier } = await cashierOf(shop);
      const body = sale(shop, [{ quantityMilli: 1000 }], { discountSantim: 500 });
      await cashier.post(`${base}/sales`, body).expect(202);
      const id = await heldId(shop, body.id);
      for (const person of [manager, cashier]) {
        await person.get(`${base}/quarantine`).expect(403);
        await person.post(`${base}/quarantine/${id}/review`, { decision: 'accept' }).expect(403);
      }
      await review(other, id, 'accept').expect(404);
      expect((await waiting(other)).total).toBe(0);
    });
  });

  describe('criterion 9: returns', () => {
    it('gives back exactly what was paid in three parts, and holds one more', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const sold = sale(shop, [{ quantityMilli: 3000, taxRateBp: 1500 }], { discountSantim: 1000, taxName: 'VAT' });
      await owner.post(`${base}/sales`, sold).expect(201);
      const [line] = sold.lines;

      const before = { quantityMilli: 0, totalSantim: 0, taxSantim: 0 };
      for (const restock of [true, true, false]) {
        const body = giveBack(sold, line, 1000, before);
        body.lines[0].restock = restock;
        const res = await owner.post(`${base}/sale-returns`, body).expect(201);
        expect(res.body.movements).toHaveLength(restock ? 1 : 0);
        before.quantityMilli += 1000;
        before.totalSantim += body.totalSantim;
        before.taxSantim += body.taxSantim;
      }
      expect(before).toMatchObject({ totalSantim: sold.totalSantim, taxSantim: sold.taxSantim });
      // Two went back on the shelf; the broken one didn't.
      expect(await stockOf(shop)).toBe(99_000);

      const detail = (await owner.get(`${base}/sales/${sold.id}`).expect(200)).body;
      expect(detail).toMatchObject({ returnedSantim: sold.totalSantim });
      expect(detail.returns).toHaveLength(3);
      expect(detail.returns.flatMap((r: { payments: { amountSantim: number }[] }) => r.payments).every((p: { amountSantim: number }) => p.amountSantim < 0)).toBe(true);

      const extra = await owner.post(`${base}/sale-returns`, giveBack(sold, line, 1000)).expect(202);
      expect(extra.body.reason).toBe('return_exceeds_sale');
    });

    it('records two phones’ returns of different parts, and holds the second of the same goods', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const { person: manager } = await join(owner, base, { locations: [{ locationId: shop.shopId, role: 'manager' }] });
      // 100.00 for 3: thirds don't divide evenly, and neither phone knows of the other's return.
      const sold = sale(shop, [{ quantityMilli: 3000 }], { discountSantim: 18_500 });
      await owner.post(`${base}/sales`, sold).expect(201);
      const answers = await Promise.all([
        owner.post(`${base}/sale-returns`, giveBack(sold, sold.lines[0], 1000)),
        manager.post(`${base}/sale-returns`, giveBack(sold, sold.lines[0], 2000)),
        manager.post(`${base}/sale-returns`, giveBack(sold, sold.lines[0], 3000)),
      ]);
      expect(answers.filter((a) => a.status === 202).length).toBeGreaterThanOrEqual(1);
      const detail = (await owner.get(`${base}/sales/${sold.id}`).expect(200)).body;
      const back = detail.returns.flatMap((r: { lines: { quantityMilli: number }[] }) => r.lines).reduce((a: number, l: { quantityMilli: number }) => a + l.quantityMilli, 0);
      expect(back).toBe(3000);
      expect(await stockOf(shop)).toBe(100_000);
    });

    it('needs sales.return, waits with a held-back sale, and refuses wrong amounts', async () => {
      const shop = await shopWithOil();
      const { owner, base } = shop;
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shop.shopId, role: 'cashier' }] });
      const sold = sale(shop, [{ quantityMilli: 2000 }]);
      await cashier.post(`${base}/sales`, sold).expect(201);
      expect((await cashier.post(`${base}/sale-returns`, giveBack(sold, sold.lines[0], 1000)).expect(202)).body.reason).toBe('permission_denied');

      const held = sale(shop, [{ quantityMilli: 1000 }], { discountSantim: 100 });
      await cashier.post(`${base}/sales`, held).expect(202);
      expect((await owner.post(`${base}/sale-returns`, giveBack(held, held.lines[0], 1000)).expect(202)).body.reason).toBe('sale_quarantined');

      const wrong = giveBack(sold, sold.lines[0], 1000);
      const more = { totalSantim: 9_600, payments: [{ id: uuid(), method: 'cash', amountSantim: 9_600 }], lines: [{ ...wrong.lines[0], totalSantim: 9_600 }] };
      expect((await owner.post(`${base}/sale-returns`, { ...wrong, ...more }).expect(422)).body.code).toBe('sale_math');
      expect((await owner.post(`${base}/sale-returns`, { ...wrong, saleId: uuid() }).expect(422)).body.code).toBe('sale_not_found');
    });
  });

  describe('criterion 10: who sees which sales', () => {
    it('shows a cashier their own, a manager the shop’s, and nobody another shop’s', async () => {
      const shop = await shopWithOil();
      const { owner, base, shopId } = shop;
      const bole = uuid();
      await owner.post(`${base}/locations`, { id: bole, kind: 'shop', name: 'Bole' }).expect(201);
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
      const { person: manager } = await join(owner, base, { locations: [{ locationId: shopId, role: 'manager' }] });
      const { person: keeper } = await join(owner, base, { locations: [{ locationId: shopId, role: 'storekeeper' }] });

      const mine = sale(shop, [{ quantityMilli: 1000 }]);
      const theirs = sale(shop, [{ quantityMilli: 2000 }], { occurredAt: '2026-12-24T10:00:00.000Z' });
      const elsewhere = sale({ ...shop, shopId: bole }, [{ quantityMilli: 1000 }]);
      await cashier.post(`${base}/sales`, mine).expect(201);
      await owner.post(`${base}/sales`, theirs).expect(201);
      await owner.post(`${base}/sales`, elsewhere).expect(201);

      const ids = async (who: Session, query = '') =>
        (await who.get(`${base}/sales?locationId=${shopId}${query}`).expect(200)).body.sales.map((s: { id: string }) => s.id);
      expect(await ids(cashier)).toEqual([mine.id]);
      expect(await ids(manager)).toEqual([theirs.id, mine.id]);
      expect(await ids(manager, '&limit=1')).toEqual([theirs.id]);
      expect(await ids(manager, `&limit=1&before=${theirs.id}`)).toEqual([mine.id]);
      expect(await ids(manager, '&to=2026-12-24T09:30:00Z')).toEqual([mine.id]);
      expect(await ids(manager, `&number=${mine.number.slice(-6)}`)).toEqual([mine.id]);

      await manager.get(`${base}/sales?locationId=${bole}`).expect(403);
      await keeper.get(`${base}/sales?locationId=${shopId}`).expect(403);
      await cashier.get(`${base}/sales/${mine.id}`).expect(200);
      for (const [who, id] of [[cashier, theirs.id], [cashier, elsewhere.id], [manager, elsewhere.id], [keeper, mine.id]] as const) {
        expect((await who.get(`${base}/sales/${id}`).expect(404)).body.code).toBe('sale_not_found');
      }
    });
  });

  describe('criterion 12: the books agree', () => {
    it('never lets the app change or delete a sale, a return or a payment (§4.1)', async () => {
      const shop = await shopWithOil();
      const ctx = { userId: shop.owner.userId, email: shop.owner.email, businessId: shop.businessId };
      for (const table of ['sales', 'sale_lines', 'sale_returns', 'sale_return_lines', 'payments']) {
        for (const statement of [`delete from ${table}`, `update ${table} set id = id`]) {
          const denied = await app
            .get(TenantDb)
            .inBusiness(ctx, (tx) => tx.execute(sql.raw(statement)))
            .then(() => null, pgErrorCode);
          expect([statement, denied]).toEqual([statement, '42501']);
        }
      }
    });

    it('balances equal the movements, sales equal their lines and payments, and only an owner’s Accept over-returns', async () => {
      const rows = await app.get(TenantDb).anonymous(async (tx) => {
        await tx.execute(sql`reset role`);
        return tx.execute(sql`
          select
            (select count(*)::int from stock_balances b where b.quantity_milli <> (select coalesce(sum(m.quantity_milli), 0) from stock_movements m where m.location_id = b.location_id and m.product_id = b.product_id)) as balances,
            (select count(*)::int from sales s where s.total_santim <> (select sum(l.total_santim) from sale_lines l where l.sale_id = s.id)) as lines,
            (select count(*)::int from sales s where s.total_santim <> (select coalesce(sum(p.amount_santim), 0) from payments p where p.sale_id = s.id)) as payments,
            (select count(*)::int from sale_returns r where r.total_santim <> -(select coalesce(sum(p.amount_santim), 0) from payments p where p.return_id = r.id)) as refunds,
            (select count(*)::int from sale_lines l where l.quantity_milli < (select coalesce(sum(r.quantity_milli), 0) from sale_return_lines r where r.sale_line_id = l.id
                and not exists (select 1 from quarantined_commands q where q.entity_id = r.return_id and q.decision = 'accept'))) as over_returned,
            (select count(*)::int from sale_lines l where not exists (select 1 from stock_movements m where m.sale_line_id = l.id and m.quantity_milli = -(l.quantity_milli * l.factor_milli / 1000))) as unmoved,
            (select count(*)::int from sales) as checked`);
      });
      const [row] = (rows as unknown as { rows: Record<string, number>[] }).rows;
      expect(row).toMatchObject({ balances: 0, lines: 0, payments: 0, refunds: 0, over_returned: 0, unmoved: 0 });
      expect(row.checked).toBeGreaterThan(10);
    });
  });
});
