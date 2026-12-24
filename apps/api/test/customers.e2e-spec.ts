import type { INestApplication } from '@nestjs/common';
import { sql } from 'drizzle-orm';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { pgErrorCode } from '../src/database/errors.js';
import { TenantDb } from '../src/database/tenant-db.js';
import { createTestApp, FakeMailer, type Session } from './helpers.js';
import { at, type Line, type Shop, shopHelpers } from './support/shop.js';

interface Change {
  entityId: string;
  data: { id: string; name: string; balanceSantim: number; version: number };
}

/** Slice 6 spec §10, the API side. */
describe('Customers and credit (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();
  const { shopWithOil, join, nextNumber, sale, giveBack, stockOf } = shopHelpers(() => app, mailer);

  beforeAll(async () => {
    app = await createTestApp(mailer);
  });
  afterAll(async () => {
    await app.close();
  });

  const roleAt = (shop: Shop, role: string) => join(shop.owner, shop.base, { locations: [{ locationId: shop.shopId, role }] });
  const giveTo = (shop: Shop, memberId: string, permission: string, granted: boolean) =>
    shop.owner.patch(`${shop.base}/members/${memberId}`, { overrides: [{ permission, granted }] }).expect(200);

  async function customer(shop: Shop, over: object = {}, by: Session = shop.owner) {
    const body = { id: uuid(), name: 'Abebe', ...over };
    await by.post(`${shop.base}/customers`, body).expect(201);
    return body;
  }
  type Person = { id: string; name: string };

  /** A sale to `who` of whole bottles at 95 birr, `paidSantim` of it in cash and the rest on credit. */
  function creditSale(shop: Shop, who: Person, bottles: number, paidSantim = 0, over: object = {}) {
    const total = bottles * 9_500;
    return sale(shop, [{ quantityMilli: bottles * 1000 }], {
      customerId: who.id,
      customerName: who.name,
      creditSantim: total - paidSantim,
      payments: paidSantim ? [{ id: uuid(), method: 'cash', amountSantim: paidSantim, tenderedSantim: paidSantim }] : [],
      ...over,
    });
  }

  const payment = (shop: Shop, who: Person, amountSantim: number, over: object = {}) => ({
    id: uuid(),
    customerId: who.id,
    locationId: shop.shopId,
    number: nextNumber(),
    totalSantim: amountSantim,
    payments: [{ id: uuid(), method: 'cash', amountSantim, tenderedSantim: amountSantim }],
    occurredAt: at,
    ...over,
  });
  const entry = (shop: Shop, who: Person, over: object) => ({ id: uuid(), customerId: who.id, locationId: shop.shopId, occurredAt: at, ...over });

  const pulled = async (person: Session, base: string, entity: string) =>
    (await person.get(`${base}/sync/${entity}/changes?limit=500`).expect(200)).body as { changes: Change[]; nextCursor: string };
  const owes = async (shop: Shop, who: Person) =>
    (await pulled(shop.owner, shop.base, 'customer-balances')).changes.findLast((c) => c.entityId === who.id)?.data.balanceSantim;
  const history = async (shop: Shop, who: Person, query = '') => (await shop.owner.get(`${shop.base}/customers/${who.id}/entries${query}`).expect(200)).body;

  describe('customers', () => {
    it('adds one once, reads an Ethiopian number, and keeps any other as it was typed', async () => {
      const shop = await shopWithOil();
      const body = { id: uuid(), name: ' Abebe Bikila ', phone: '0911 22 33 44', note: 'Next to the mosque' };
      const made = await shop.owner.post(`${shop.base}/customers`, body).set('Idempotency-Key', body.id).expect(201);
      expect(made.body).toEqual({
        id: body.id,
        name: 'Abebe Bikila',
        phone: '+251911223344',
        note: 'Next to the mosque',
        creditLimitSantim: null,
        archived: false,
        version: 1,
      });
      await shop.owner.post(`${shop.base}/customers`, body).expect(200);
      const landline = await customer(shop, { phone: '011 551 2345' });
      const people = (await pulled(shop.owner, shop.base, 'customers')).changes;
      expect(people.map((c) => c.data)).toMatchObject([{ phone: '+251911223344' }, { id: landline.id, phone: '011 551 2345' }]);
    });

    it('criterion 8: changes to different details are both kept, and a stale one gets the current state', async () => {
      const shop = await shopWithOil();
      const { person: manager } = await roleAt(shop, 'manager');
      const who = await customer(shop);
      const path = `${shop.base}/customers/${who.id}`;
      await shop.owner.patch(path, { phone: '0911223344' }).set('If-Match', '"1"').expect(200);
      const stale = await manager.patch(path, { creditLimitSantim: 500_000 }).set('If-Match', '"1"').expect(412);
      expect(stale.body).toMatchObject({ code: 'version_conflict', details: { current: { phone: '+251911223344', version: 2 } } });
      // The phone sends it again on top of the current version: only what it changed.
      const kept = await manager.patch(path, { creditLimitSantim: 500_000 }).set('If-Match', '"2"').expect(200);
      expect(kept.body).toMatchObject({ phone: '+251911223344', creditLimitSantim: 500_000, version: 3 });
      expect((await manager.patch(path, { archived: true, creditLimitSantim: null }).expect(200)).body).toMatchObject({ archived: true, creditLimitSantim: null });
      // Archived meanwhile: the sale was made all the same.
      await shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, 1)).expect(201);
    });

    it('editing, old debts, corrections and cancelling need customers.manage', async () => {
      const shop = await shopWithOil();
      const { person: cashier } = await roleAt(shop, 'cashier');
      const who = await customer(shop, {}, cashier);
      await cashier.patch(`${shop.base}/customers/${who.id}`, { name: 'Kebede' }).expect(403);
      expect((await cashier.post(`${shop.base}/customer-entries`, entry(shop, who, { kind: 'opening', amountSantim: 100 })).expect(202)).body.reason).toBe(
        'permission_denied',
      );
      const received = payment(shop, who, 5_000);
      await cashier.post(`${shop.base}/customer-payments`, received).expect(201);
      await cashier.post(`${shop.base}/customer-payments/${received.id}/cancel`, { reason: 'Mistake' }).expect(403);
    });
  });

  describe('criterion 1: a sale partly on credit', () => {
    it('is recorded once, and the rest is owed', async () => {
      const shop = await shopWithOil();
      const { person: manager } = await roleAt(shop, 'manager');
      const who = await customer(shop, {}, manager);
      const body = creditSale(shop, who, 10, 30_000);
      const res = await manager.post(`${shop.base}/sales`, body).set('Idempotency-Key', body.id).expect(201);
      expect(res.body.sale).toMatchObject({ customerId: who.id, customerName: 'Abebe', totalSantim: 95_000, creditSantim: 65_000 });
      expect(res.body.customer).toMatchObject({
        entry: { id: body.id, kind: 'sale', amountSantim: 65_000, saleId: body.id, balanceVersion: 1 },
        balance: { id: who.id, balanceSantim: 65_000, version: 1, lastPaidAt: null },
      });
      await manager.post(`${shop.base}/sales`, body).set('Idempotency-Key', body.id).expect(201);
      expect((await manager.post(`${shop.base}/sales`, body).expect(200)).body.customer.balance.balanceSantim).toBe(65_000);
      expect(await owes(shop, who)).toBe(65_000);
      expect((await manager.get(`${shop.base}/sales?locationId=${shop.shopId}`).expect(200)).body.sales).toMatchObject([{ customerName: 'Abebe', creditSantim: 65_000 }]);
    });

    it('criterion 13: a phone with the previous version still sells and returns', async () => {
      const shop = await shopWithOil();
      const walkIn = sale(shop, [{ quantityMilli: 2000 }]);
      expect(walkIn).not.toHaveProperty('creditSantim');
      const res = await shop.owner.post(`${shop.base}/sales`, walkIn).expect(201);
      expect(res.body).toMatchObject({ customer: null, sale: { customerId: null, customerName: null, creditSantim: 0 } });
      const back = await shop.owner.post(`${shop.base}/sale-returns`, giveBack(walkIn, walkIn.lines[0], 1000)).expect(201);
      expect(back.body).toMatchObject({ customer: null, return: { creditSantim: 0 } });
    });

    it('refuses what no phone sends: a debt without a customer, an unknown customer, amounts that do not add up', async () => {
      const shop = await shopWithOil();
      const other = await shopWithOil();
      const who = await customer(shop);
      const code = async (body: object) => (await shop.owner.post(`${shop.base}/sales`, body).expect(422)).body.code;
      const good = creditSale(shop, who, 1);
      expect(await code({ ...good, customerId: undefined, customerName: undefined })).toBe('credit_without_customer');
      expect(await code({ ...good, creditSantim: 9_000 })).toBe('payments_mismatch');
      expect(await code(creditSale(shop, await customer(other), 1))).toBe('customer_not_found');
      await shop.owner.post(`${shop.base}/sales`, { ...good, customerName: undefined }).expect(400);
      expect(await stockOf(shop)).toBe(100_000);
      expect(await owes(shop, who)).toBeUndefined();
    });

    it('records a sale above the limit, and says so in the audit log', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop);
      await shop.owner.patch(`${shop.base}/customers/${who.id}`, { creditLimitSantim: 10_000 }).expect(200);
      const [within, above] = [creditSale(shop, who, 1), creditSale(shop, who, 1)];
      await shop.owner.post(`${shop.base}/sales`, within).expect(201);
      await shop.owner.post(`${shop.base}/sales`, above).expect(201);
      const ctx = { businessId: shop.businessId, userId: shop.owner.userId, email: shop.owner.email };
      const rows = await app
        .get(TenantDb)
        .inBusiness(ctx, (tx) => tx.execute(sql`select entity_id, after ->> 'overLimit' as over from audit_log where action = 'sale.create'`));
      const over = new Map((rows as unknown as { rows: { entity_id: string; over: string }[] }).rows.map((r) => [r.entity_id, r.over]));
      expect([over.get(within.id), over.get(above.id)]).toEqual(['false', 'true']);
    });
  });

  describe('criteria 2 and 3: permissions lost while offline', () => {
    it('holds a sale on credit whole, and records it with its debt when the owner accepts', async () => {
      const shop = await shopWithOil();
      const { person: cashier, memberId } = await roleAt(shop, 'cashier');
      const who = await customer(shop, {}, cashier);
      const held = creditSale(shop, who, 2, 9_500);
      expect((await cashier.post(`${shop.base}/sales`, held).expect(202)).body.reason).toBe('permission_denied');
      expect(await stockOf(shop)).toBe(100_000);
      expect(await owes(shop, who)).toBeUndefined();
      // Naming the customer on a sale paid in full needs nothing more.
      await cashier.post(`${shop.base}/sales`, creditSale(shop, who, 1, 9_500)).expect(201);
      expect(await owes(shop, who)).toBe(0);

      const waiting = await shop.owner.get(`${shop.base}/quarantine`).expect(200);
      expect(waiting.body.commands).toMatchObject([{ entityId: held.id, details: { permission: 'sales.credit' } }]);
      await shop.owner.post(`${shop.base}/quarantine/${waiting.body.commands[0].id}/review`, { decision: 'accept' }).expect(200);
      expect(await owes(shop, who)).toBe(9_500);
      expect(await stockOf(shop)).toBe(97_000);

      await giveTo(shop, memberId, 'sales.credit', true);
      await cashier.post(`${shop.base}/sales`, creditSale(shop, who, 1)).expect(201);
      expect(await owes(shop, who)).toBe(19_000);
    });

    it('records the customer someone added before they were deactivated, and holds their sale', async () => {
      const shop = await shopWithOil();
      // They share the owner's phone, which sends what waited there.
      const { person: cashier, memberId } = await join(shop.owner, shop.base, { locations: [{ locationId: shop.shopId, role: 'cashier' }] }, shop.owner.deviceId);
      await shop.owner.patch(`${shop.base}/members/${memberId}`, { status: 'deactivated' }).expect(200);
      const who = { id: uuid(), name: 'Chaltu' };
      const as = (path: string, body: object) => shop.owner.post(`${shop.base}${path}`, body).set('X-Actor-Id', cashier.userId);
      await as('/customers', who).expect(201);
      expect((await as('/sales', creditSale(shop, who, 1)).expect(202)).body.reason).toBe('actor_deactivated');
      expect((await as('/customer-payments', payment(shop, who, 500)).expect(202)).body.reason).toBe('actor_deactivated');
      expect((await pulled(shop.owner, shop.base, 'customers')).changes.map((c) => c.data.name)).toEqual(['Chaltu']);
    });

    it('lets the owner accept a payment and a correction, and dismiss an old debt', async () => {
      const shop = await shopWithOil();
      const { person: storekeeper } = await roleAt(shop, 'storekeeper');
      const who = await customer(shop);
      const received = payment(shop, who, 2_000, { number: nextNumber('D07') });
      const more = entry(shop, who, { kind: 'correction', reason: 'mistake', amountSantim: 700 });
      const old = entry(shop, who, { kind: 'opening', amountSantim: 100_000 });
      await storekeeper.post(`${shop.base}/customer-payments`, received).expect(202);
      for (const e of [more, old]) await storekeeper.post(`${shop.base}/customer-entries`, e).expect(202);
      // Its number is used up, though the payment waits.
      expect((await storekeeper.get(`${shop.base}/access`).expect(200)).body.lastNumber).toBe(Number(received.number.slice(-6)));

      const { commands } = (await shop.owner.get(`${shop.base}/quarantine`).expect(200)).body as { commands: { id: string; entity: string; entityId: string }[] };
      expect(commands.map((c) => c.entity)).toEqual(['customer-payments', 'customer-entries', 'customer-entries']);
      for (const c of commands) {
        const decision = c.entityId === old.id ? { decision: 'dismiss', note: 'Not true' } : { decision: 'accept' };
        await shop.owner.post(`${shop.base}/quarantine/${c.id}/review`, decision).expect(200);
      }
      expect(await owes(shop, who)).toBe(-1_300);
      expect((await history(shop, who)).entries).toMatchObject([{ actorName: 'Kebede' }, { actorName: 'Kebede' }]);
    });
  });

  describe('criteria 4, 7 and 11: money received', () => {
    it('records what two phones collected, once each, and the customer has paid ahead', async () => {
      const shop = await shopWithOil();
      const { person: cashier } = await roleAt(shop, 'cashier');
      const who = await customer(shop);
      await shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, 2)).expect(201);
      const [mine, theirs] = [payment(shop, who, 19_000), payment(shop, who, 19_000, { number: nextNumber('D02'), occurredAt: '2026-12-24T10:00:00.000Z' })];
      const answers = await Promise.all([
        shop.owner.post(`${shop.base}/customer-payments`, mine).set('Idempotency-Key', mine.id),
        shop.owner.post(`${shop.base}/customer-payments`, mine).set('Idempotency-Key', mine.id),
        cashier.post(`${shop.base}/customer-payments`, theirs).set('Idempotency-Key', theirs.id),
      ]);
      expect(answers.map((a) => a.status)).toEqual([201, 201, 201]);
      expect(answers[2].body.payment).toMatchObject({ number: theirs.number, numberRepeated: false, totalSantim: 19_000 });
      await cashier.post(`${shop.base}/customer-payments`, theirs).expect(200);
      expect(await owes(shop, who)).toBe(-19_000);
      const last = (await pulled(shop.owner, shop.base, 'customer-balances')).changes.at(-1)!.data;
      expect(last).toMatchObject({ version: 3, lastPaidAt: '2026-12-24T10:00:00.000Z' });
      expect((await cashier.get(`${shop.base}/access`).expect(200)).body.lastNumber).toBe(Number(theirs.number.slice(-6)));
    });

    it('refuses methods that do not add up, and an unknown customer', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop);
      const code = async (body: object) => (await shop.owner.post(`${shop.base}/customer-payments`, body).expect(422)).body.code;
      expect(await code(payment(shop, who, 1_000, { totalSantim: 2_000 }))).toBe('payments_mismatch');
      expect(await code(payment(shop, { id: uuid(), name: 'Nobody' }, 1_000))).toBe('customer_not_found');
      expect(await code(payment(shop, who, 1_000, { locationId: uuid() }))).toBe('location_not_found');
    });

    it('cancels one once: the debt and the money by method come back', async () => {
      const shop = await shopWithOil();
      const { person: manager } = await roleAt(shop, 'manager');
      const who = await customer(shop);
      await shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, 2)).expect(201);
      const right = payment(shop, who, 4_000);
      const wrong = payment(shop, who, 15_000, {
        occurredAt: '2026-12-24T11:00:00.000Z',
        payments: [
          { id: uuid(), method: 'cash', amountSantim: 5_000, tenderedSantim: 10_000 },
          { id: uuid(), method: 'telebirr', amountSantim: 10_000, reference: 'TX-9' },
        ],
      });
      for (const p of [right, wrong]) await manager.post(`${shop.base}/customer-payments`, p).expect(201);
      const cancel = () => manager.post(`${shop.base}/customer-payments/${wrong.id}/cancel`, { reason: 'It was Kebede' });
      const answers = await Promise.all([cancel(), cancel(), cancel()]);
      expect(answers.map((a) => a.status).toSorted((a, b) => a - b)).toEqual([200, 422, 422]);
      expect(answers.find((a) => a.status === 422)!.body.code).toBe('already_cancelled');
      // The latest payment that still stands is the first one again.
      expect(answers.find((a) => a.status === 200)!.body.customer).toMatchObject({
        entry: { kind: 'payment_cancelled', amountSantim: 15_000, paymentId: wrong.id, note: 'It was Kebede' },
        balance: { balanceSantim: 15_000, lastPaidAt: at },
      });
      const { entries } = await history(shop, who);
      expect(entries).toMatchObject([
        {
          kind: 'payment_cancelled',
          number: wrong.number,
          cancelled: false,
          payments: [
            { method: 'cash', amountSantim: -5_000 },
            { method: 'telebirr', amountSantim: -10_000, reference: 'TX-9' },
          ],
        },
        { kind: 'payment', cancelled: true, payments: [{ amountSantim: 5_000 }, { amountSantim: 10_000 }] },
        { kind: 'payment', cancelled: false },
        { kind: 'sale', totalSantim: 19_000 },
      ]);
      await manager.post(`${shop.base}/customer-payments/${uuid()}/cancel`, { reason: 'x' }).expect(404);
    });

    it('fixes a location’s code once a payment used it', async () => {
      const shop = await shopWithOil();
      await shop.owner.post(`${shop.base}/customer-payments`, payment(shop, await customer(shop), 100)).expect(201);
      expect((await shop.owner.patch(`${shop.base}/locations/${shop.shopId}`, { code: 'ZZ9' }).expect(422)).body.code).toBe('location_code_used');
    });
  });

  describe('criterion 5: returns of a sale on credit', () => {
    it('takes three parts off the debt by exactly what they were worth', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop);
      const body = creditSale(shop, who, 3, 0, {});
      await shop.owner.post(`${shop.base}/sales`, body).expect(201);
      const line = body.lines[0] as Line;
      let before = { quantityMilli: 0, totalSantim: 0, taxSantim: 0 };
      for (const [part, left] of [
        [1333, 15_836],
        [1333, 3_172],
        [334, 0],
      ]) {
        const back = giveBack(body, line, part, before);
        const res = await shop.owner.post(`${shop.base}/sale-returns`, { ...back, creditSantim: back.totalSantim, payments: [] }).expect(201);
        expect(res.body.customer).toMatchObject({ entry: { id: back.id, kind: 'return', amountSantim: -back.totalSantim }, balance: { balanceSantim: left } });
        before = { quantityMilli: before.quantityMilli + part, totalSantim: before.totalSantim + back.totalSantim, taxSantim: 0 };
      }
      expect(await owes(shop, who)).toBe(0);
    });

    it('gives part back in money, and none of it on credit without a customer', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop);
      const body = creditSale(shop, who, 2, 15_000);
      await shop.owner.post(`${shop.base}/sales`, body).expect(201);
      const split = { creditSantim: 4_000, payments: [{ id: uuid(), method: 'cash', amountSantim: 15_000 }] };
      const back = giveBack(body, body.lines[0], 2000, undefined, split);
      expect((await shop.owner.post(`${shop.base}/sale-returns`, { ...back, creditSantim: 4_001 }).expect(422)).body.code).toBe('payments_mismatch');
      const res = await shop.owner.post(`${shop.base}/sale-returns`, back).expect(201);
      expect(res.body.return).toMatchObject({ creditSantim: 4_000, payments: [{ amountSantim: -15_000 }] });
      expect(await owes(shop, who)).toBe(0);

      const walkIn = sale(shop, [{ quantityMilli: 1000 }]);
      await shop.owner.post(`${shop.base}/sales`, walkIn).expect(201);
      const wrong = giveBack(walkIn, walkIn.lines[0], 1000, undefined, { creditSantim: 9_500, payments: [] });
      expect((await shop.owner.post(`${shop.base}/sale-returns`, wrong).expect(422)).body.code).toBe('credit_without_customer');
    });
  });

  describe('old debts and corrections', () => {
    it('enters an old debt once, and corrects with a reason', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop);
      const post = (over: object) => shop.owner.post(`${shop.base}/customer-entries`, entry(shop, who, over));
      const answers = await Promise.all([post({ kind: 'opening', amountSantim: 80_000 }), post({ kind: 'opening', amountSantim: 80_000 })]);
      expect(answers.map((a) => a.status).toSorted((a, b) => a - b)).toEqual([201, 422]);
      expect(answers.find((a) => a.status === 422)!.body.code).toBe('opening_exists');
      await post({ kind: 'correction', reason: 'wont_be_paid', amountSantim: -30_000 }).expect(201);
      await post({ kind: 'correction', reason: 'other', amountSantim: 500, note: 'Transport' }).expect(201);
      expect(await owes(shop, who)).toBe(50_500);
      // Nothing to correct, a loss that adds to the debt, "other" without a note, an old debt below zero.
      for (const wrong of [
        { kind: 'correction', reason: 'mistake', amountSantim: 0 },
        { kind: 'correction', reason: 'wont_be_paid', amountSantim: 100 },
        { kind: 'correction', reason: 'other', amountSantim: 100 },
        { kind: 'opening', amountSantim: -100 },
        { kind: 'opening', amountSantim: 100, reason: 'mistake' },
      ]) {
        await post(wrong).expect(400);
      }
    });
  });

  describe('criteria 9 and 10: who sees customers', () => {
    it('never sends them to a storekeeper’s phone, and starts over when the permission comes or goes', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop, { phone: '0911223344' });
      await shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, 1)).expect(201);
      const { person: storekeeper } = await roleAt(shop, 'storekeeper');
      const { person: cashier, memberId } = await roleAt(shop, 'cashier');
      for (const entity of ['customers', 'customer-balances']) {
        expect((await pulled(storekeeper, shop.base, entity)).changes).toEqual([]);
        expect((await pulled(cashier, shop.base, entity)).changes).toHaveLength(1);
      }
      expect((await storekeeper.get(`${shop.base}/customers/${who.id}/entries`).expect(403)).body.code).toBe('permission_denied');
      await cashier.get(`${shop.base}/customers/${who.id}/entries`).expect(200);

      const path = `${shop.base}/sync/customers/changes?cursor=`;
      const seen = await pulled(cashier, shop.base, 'customers');
      await giveTo(shop, memberId, 'payments.customer_collect', false);
      await cashier.get(path + seen.nextCursor).expect(410);
      const none = await pulled(cashier, shop.base, 'customers');
      expect(none.changes).toEqual([]);
      await cashier.get(path + none.nextCursor).expect(200);
      await giveTo(shop, memberId, 'sales.credit', true);
      await cashier.get(path + none.nextCursor).expect(410);
    });

    it('keeps each business’s customers apart', async () => {
      const [shop, other] = [await shopWithOil(), await shopWithOil()];
      const who = await customer(shop);
      const received = payment(shop, who, 100);
      await shop.owner.post(`${shop.base}/customer-payments`, received).expect(201);
      await other.owner.get(`${other.base}/customers/${who.id}/entries`).expect(404);
      await other.owner.patch(`${other.base}/customers/${who.id}`, { name: 'Mine' }).expect(404);
      await other.owner.post(`${other.base}/customer-payments/${received.id}/cancel`, { reason: 'x' }).expect(404);
      await other.owner.get(`${shop.base}/customers/${who.id}/entries`).expect(404);
      expect((await pulled(other.owner, other.base, 'customers')).changes).toEqual([]);
      const ctx = { businessId: other.businessId, userId: other.owner.userId, email: other.owner.email };
      for (const table of ['customers', 'customer_balances', 'customer_payments', 'customer_entries']) {
        const res = await app.get(TenantDb).inBusiness(ctx, (tx) => tx.execute(sql.raw(`select count(*)::int as n from ${table}`)));
        expect([table, (res as unknown as { rows: { n: number }[] }).rows[0].n]).toEqual([table, 0]);
      }
    });
  });

  describe('criteria 6 and 12: the books agree', () => {
    it('adds up in the order things were made, whatever order they arrive in, and by period', async () => {
      const shop = await shopWithOil();
      const who = await customer(shop);
      const day = (d: number) => ({ occurredAt: `2026-12-${String(d).padStart(2, '0')}T09:00:00.000Z` });
      // The sale of the 2nd was offline and arrives last.
      await shop.owner.post(`${shop.base}/customer-payments`, payment(shop, who, 9_000, day(10))).expect(201);
      await shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, 1, 0, day(20))).expect(201);
      await shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, 2, 0, day(2))).expect(201);
      const all = await history(shop, who);
      expect(all.entries.map((e: { balanceSantim: number }) => e.balanceSantim)).toEqual([19_500, 10_000, 19_000]);
      expect(all).toMatchObject({ startSantim: 0, next: null });

      const period = await history(shop, who, '?from=2026-12-05T00:00:00Z&to=2026-12-15T00:00:00Z');
      expect(period).toMatchObject({ startSantim: 19_000, entries: [{ kind: 'payment', amountSantim: -9_000, balanceSantim: 10_000 }] });
      expect(await history(shop, who, '?from=2026-12-21T00:00:00Z')).toMatchObject({ startSantim: 19_500, entries: [] });

      const first = await history(shop, who, '?limit=2');
      const second = await history(shop, who, `?limit=2&before=${first.next}`);
      expect([...first.entries, ...second.entries]).toEqual(all.entries);
      expect(second.next).toBeNull();
      const elsewhere = await customer(shop);
      await shop.owner.get(`${shop.base}/customers/${elsewhere.id}/entries?before=${first.next}`).expect(404);
    });

    it('keeps the balance right when everything arrives at once', async () => {
      const shop = await shopWithOil();
      const people = [await customer(shop), await customer(shop)];
      const sent = people.flatMap((who) =>
        [1, 2, 3, 4].flatMap((n) => [
          shop.owner.post(`${shop.base}/sales`, creditSale(shop, who, n)),
          shop.owner.post(`${shop.base}/customer-payments`, payment(shop, who, n * 1_111)),
          shop.owner.post(`${shop.base}/customer-entries`, entry(shop, who, { kind: 'correction', reason: 'mistake', amountSantim: n % 2 ? 77 : -33 })),
        ]),
      );
      expect((await Promise.all(sent)).map((r) => r.status)).toEqual(sent.map(() => 201));
      for (const who of people) expect(await owes(shop, who)).toBe(10 * 9_500 - 11_110 + 2 * 77 - 2 * 33);
    });

    it('never lets the app change or delete an entry or a payment', async () => {
      const shop = await shopWithOil();
      const ctx = { userId: shop.owner.userId, email: shop.owner.email, businessId: shop.businessId };
      const statements = ['customer_entries', 'customer_payments'].flatMap((t) => [`delete from ${t}`, `update ${t} set id = id`]);
      for (const statement of [...statements, 'delete from customers', 'delete from customer_balances']) {
        const denied = await app
          .get(TenantDb)
          .inBusiness(ctx, (tx) => tx.execute(sql.raw(statement)))
          .then(() => null, pgErrorCode);
        expect([statement, denied]).toEqual([statement, '42501']);
      }
    });

    it('balances equal their entries, and entries equal what made them', async () => {
      const rows = await app.get(TenantDb).anonymous(async (tx) => {
        await tx.execute(sql`reset role`);
        return tx.execute(sql`
          select
            (select count(*)::int from customer_balances b where (b.balance_santim, b.version) is distinct from
              (select (sum(e.amount_santim)::bigint, count(*)::int) from customer_entries e where e.customer_id = b.customer_id)) as balances,
            (select count(*)::int from (select balance_santim, sum(amount_santim) over (partition by customer_id order by balance_version) as running from customer_entries) e
              where e.balance_santim <> e.running) as steps,
            (select count(*)::int from sales s where s.customer_id is not null and not exists
              (select 1 from customer_entries e where e.id = s.id and e.sale_id = s.id and e.customer_id = s.customer_id and e.amount_santim = s.credit_santim)) as sales,
            (select count(*)::int from sale_returns r join sales s on s.id = r.sale_id where s.customer_id is not null and not exists
              (select 1 from customer_entries e where e.id = r.id and e.return_id = r.id and e.customer_id = s.customer_id and e.amount_santim = -r.credit_santim)) as returns,
            (select count(*)::int from customer_payments c where c.total_santim <> (select sum(p.amount_santim) from payments p where p.customer_payment_id = c.id and p.amount_santim > 0)
              or not exists (select 1 from customer_entries e where e.id = c.id and e.amount_santim = -c.total_santim)) as payments,
            (select count(*)::int from customer_entries e where e.kind = 'payment_cancelled' and 0 <> (select sum(p.amount_santim) from payments p where p.customer_payment_id = e.payment_id)) as cancelled,
            (select count(*)::int from customer_entries) as checked`);
      });
      const [row] = (rows as unknown as { rows: Record<string, number>[] }).rows;
      expect(row).toMatchObject({ balances: 0, steps: 0, sales: 0, returns: 0, payments: 0, cancelled: 0 });
      expect(row.checked).toBeGreaterThan(30);
    });
  });
});
