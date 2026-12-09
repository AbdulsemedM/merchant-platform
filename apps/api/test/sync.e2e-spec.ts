import type { INestApplication } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { TenantDb } from '../src/database/tenant-db.js';
import { appendFeed } from '../src/sync/write.js';
import { createTestApp, FakeMailer, randomPhone, type Session, signUp } from './helpers.js';
import { TestCommandModule } from './support/test-command.module.js';

/** Slice 2 spec §10. */
describe('Sync (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();

  beforeAll(async () => {
    app = await createTestApp(mailer, [TestCommandModule]);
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
    return { owner, businessId, shopId, base: `/businesses/${businessId}` };
  }

  /** Invites someone with `body`, signs them up on `deviceId` (a new phone unless given) and accepts. */
  async function join(owner: Session, base: string, body: object, deviceId?: string) {
    const email = `staff-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Staff', ...body }).expect(201);
    const person = await signUp(app, mailer, email, deviceId);
    await person.post(`/invitations/${invite.body.id}/accept`).expect(200);
    return { person, memberId: invite.body.id as string };
  }

  async function auditActions(owner: Session, base: string) {
    const page = await owner.get(`${base}/audit?limit=100`).expect(200);
    return page.body.items as { action: string; entityId: string; actorUserId: string; deviceId: string }[];
  }

  function pullAll(person: Session, base: string, entity: string, cursor?: string) {
    const query = cursor ? `?cursor=${cursor}` : '';
    return person.get(`${base}/sync/${entity}/changes${query}`);
  }

  describe('idempotency', () => {
    it('applies a repeated create once and answers it the same way', async () => {
      const { owner, base } = await ownerWithBusiness();
      const key = uuid();
      const body = { id: uuid(), kind: 'warehouse', name: 'Piassa store' };
      const first = await owner.post(`${base}/locations`, body).set('Idempotency-Key', key).expect(201);
      const again = await owner.post(`${base}/locations`, body).set('Idempotency-Key', key).expect(201);
      expect(again.body).toEqual(first.body);
      expect(again.headers['idempotent-replayed']).toBe('true');
      expect(again.headers.etag).toBe('"1"');

      const creates = (await auditActions(owner, base)).filter((a) => a.action === 'location.create' && a.entityId === body.id);
      expect(creates).toHaveLength(1);

      const reused = await owner.post(`${base}/locations`, { ...body, name: 'Other' }).set('Idempotency-Key', key).expect(422);
      expect(reused.body.code).toBe('idempotency_key_reused');
    });

    it('makes concurrent repeats wait for the first instead of failing', async () => {
      const { owner, base } = await ownerWithBusiness();
      const key = uuid();
      const body = { id: uuid(), kind: 'shop', name: 'Bole shop' };
      const answers = await Promise.all([1, 2, 3].map(() => owner.post(`${base}/locations`, body).set('Idempotency-Key', key)));
      expect(answers.map((a) => a.status)).toEqual([201, 201, 201]);
      const creates = (await auditActions(owner, base)).filter((a) => a.action === 'location.create' && a.entityId === body.id);
      expect(creates).toHaveLength(1);
    });

    it('refuses a malformed key', async () => {
      const { owner, base } = await ownerWithBusiness();
      const res = await owner.post(`${base}/locations`, { id: uuid(), kind: 'shop', name: 'X' }).set('Idempotency-Key', 'has space').expect(400);
      expect(res.body.code).toBe('invalid_idempotency_key');
    });
  });

  describe('versions', () => {
    it('refuses a stale If-Match with the current state, and answers the new version in ETag', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const ok = await owner.patch(`${base}/locations/${shopId}`, { name: 'Merkato main' }).set('If-Match', '"1"').expect(200);
      expect(ok.headers.etag).toBe('"2"');

      const stale = await owner.patch(`${base}/locations/${shopId}`, { name: 'Merkato 1' }).set('If-Match', '1').expect(412);
      expect(stale.body).toMatchObject({ code: 'version_conflict', details: { currentVersion: 2, current: { name: 'Merkato main', version: 2 } } });

      const bad = await owner.patch(`${base}/locations/${shopId}`, { name: 'x' }).set('If-Match', 'abc').expect(400);
      expect(bad.body.code).toBe('invalid_if_match');
    });

    it('versions the business settings the same way', async () => {
      const { owner, base } = await ownerWithBusiness();
      const ok = await owner.patch(base, { lockAfterMinutes: 10 }).set('If-Match', '"1"').expect(200);
      expect(ok.headers.etag).toBe('"2"');
      await owner.patch(base, { lockAfterMinutes: 15 }).set('If-Match', '"1"').expect(412);
    });
  });

  describe('who made the change', () => {
    it('records the actor named by X-Actor-Id when a shared phone sends their work', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { person: partner } = await join(owner, base, { businessWideRole: 'owner' }, owner.deviceId);

      // The partner's edit, sent later under the owner's token.
      await owner.patch(`${base}/locations/${shopId}`, { name: 'Merkato 1' }).set('X-Actor-Id', partner.userId).expect(200);
      const [last] = await auditActions(owner, base);
      expect(last).toMatchObject({ action: 'location.update', actorUserId: partner.userId, deviceId: owner.deviceId });

      const feed = await pullAll(owner, base, 'locations').expect(200);
      expect(feed.body.changes.at(-1)).toMatchObject({ entityId: shopId, data: { name: 'Merkato 1' } });
    });

    it('refuses an actor who never signed in on this phone, and the header outside sync writes', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { person: elsewhere } = await join(owner, base, { businessWideRole: 'owner' });

      const res = await owner.patch(`${base}/locations/${shopId}`, { name: 'x' }).set('X-Actor-Id', elsewhere.userId).expect(403);
      expect(res.body.code).toBe('actor_not_on_device');
      await owner.patch(`${base}/locations/${shopId}`, { name: 'x' }).set('X-Actor-Id', 'not-a-uuid').expect(403);

      const admin = await owner.get(`${base}/members`).set('X-Actor-Id', elsewhere.userId).expect(400);
      expect(admin.body.code).toBe('actor_not_accepted');
    });

    it("checks the actor's permissions, not the carrier's", async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { person: cashier, memberId } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] }, owner.deviceId);

      const denied = await owner.patch(`${base}/locations/${shopId}`, { name: 'x' }).set('X-Actor-Id', cashier.userId).expect(403);
      expect(denied.body.code).toBe('permission_denied');

      // The owner carries a manager's edit made before the manager was deactivated: refused, not applied.
      await owner.patch(`${base}/members/${memberId}`, { businessWideRole: 'owner', locations: [] }).expect(200);
      await owner.patch(`${base}/members/${memberId}`, { status: 'deactivated' }).expect(200);
      const removed = await owner.patch(`${base}/locations/${shopId}`, { name: 'x' }).set('X-Actor-Id', cashier.userId).expect(403);
      expect(removed.body.code).toBe('access_removed');
    });
  });

  describe('quarantine', () => {
    it('stores a command from someone deactivated while offline, answers 202, and lets later work through', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const { person: cashier, memberId } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] }, owner.deviceId);

      // Applied while the cashier is active.
      const applied = await owner.post(`${base}/test-commands`, { id: uuid(), locationId: shopId }).set('X-Actor-Id', cashier.userId).expect(201);
      expect(applied.body.status).toBe('applied');

      await owner.patch(`${base}/members/${memberId}`, { status: 'deactivated' }).expect(200);
      const sale = { id: uuid(), locationId: shopId, occurredAt: '2026-12-09T08:00:00Z' };
      const key = uuid();
      const held = await owner.post(`${base}/test-commands`, sale).set('X-Actor-Id', cashier.userId).set('Idempotency-Key', key).expect(202);
      expect(held.body).toMatchObject({ status: 'quarantined', reason: 'actor_deactivated' });
      // A retry gets the same answer; nothing is stored twice.
      const retry = await owner.post(`${base}/test-commands`, sale).set('X-Actor-Id', cashier.userId).set('Idempotency-Key', key).expect(202);
      expect(retry.body).toEqual(held.body);

      const after = await owner.post(`${base}/test-commands`, { id: uuid(), locationId: shopId }).expect(201);
      expect(after.body.status).toBe('applied');

      const applies = (await auditActions(owner, base)).filter((a) => a.action === 'test.command');
      expect(applies).toHaveLength(2);
      expect((await owner.get(`${base}/sync/status`).expect(200)).body.quarantined).toBe(1);
    });

    it('quarantines a command at a location where the actor holds no permission', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const otherShop = uuid();
      await owner.post(`${base}/locations`, { id: otherShop, kind: 'shop', name: 'Bole' }).expect(201);
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });

      const held = await cashier.post(`${base}/test-commands`, { id: uuid(), locationId: otherShop }).expect(202);
      expect(held.body.reason).toBe('permission_denied');
      expect((await cashier.get(`${base}/sync/status`).expect(200)).body.quarantined).toBeNull();
    });
  });

  describe('pull', () => {
    it('gives a new phone everything it may see, in pages, and nothing more after that', async () => {
      const { owner, base, businessId, shopId } = await ownerWithBusiness();
      const store = uuid();
      await owner.post(`${base}/locations`, { id: store, kind: 'warehouse', name: 'Piassa store' }).expect(201);

      const first = await owner.get(`${base}/sync/locations/changes?limit=1`).expect(200);
      expect(first.body).toMatchObject({ hasMore: true, changes: [{ entityId: shopId, type: 'upsert', version: '1' }] });
      const second = await pullAll(owner, base, 'locations', first.body.nextCursor).expect(200);
      expect(second.body).toMatchObject({ hasMore: false, changes: [{ entityId: store, data: { name: 'Piassa store', kind: 'warehouse' } }] });
      const third = await pullAll(owner, base, 'locations', second.body.nextCursor).expect(200);
      expect(third.body.changes).toEqual([]);
      expect(third.body.nextCursor).toBe(second.body.nextCursor);

      const biz = await pullAll(owner, base, 'business').expect(200);
      expect(biz.body.changes).toEqual([expect.objectContaining({ entityId: businessId, data: expect.objectContaining({ name: 'Almaz Trading' }) })]);
    });

    it('shows a phone only the locations its people work at, and starts over when that changes', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const bole = uuid();
      await owner.post(`${base}/locations`, { id: bole, kind: 'shop', name: 'Bole' }).expect(201);
      const { person: cashier, memberId } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });

      const mine = await pullAll(cashier, base, 'locations').expect(200);
      expect(mine.body.changes.map((c: { entityId: string }) => c.entityId)).toEqual([shopId]);
      // Business-wide data still reaches everyone.
      expect((await pullAll(cashier, base, 'business').expect(200)).body.changes).toHaveLength(1);

      await owner
        .patch(`${base}/members/${memberId}`, { locations: [{ locationId: shopId, role: 'cashier' }, { locationId: bole, role: 'cashier' }] })
        .expect(200);
      const gone = await pullAll(cashier, base, 'locations', mine.body.nextCursor).expect(410);
      expect(gone.body.code).toBe('cursor_expired');
      const again = await pullAll(cashier, base, 'locations').expect(200);
      expect(again.body.changes.map((c: { entityId: string }) => c.entityId).sort()).toEqual([shopId, bole].sort());
    });

    it('pulls for everyone signed in on the phone together', async () => {
      const { owner, base, shopId } = await ownerWithBusiness();
      const bole = uuid();
      await owner.post(`${base}/locations`, { id: bole, kind: 'shop', name: 'Bole' }).expect(201);
      const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
      // A business-wide manager signs in on the cashier's phone too.
      await join(owner, base, { businessWideRole: 'manager' }, cashier.deviceId);

      const both = await pullAll(cashier, base, 'locations').expect(200);
      expect(both.body.changes.map((c: { entityId: string }) => c.entityId).sort()).toEqual([shopId, bole].sort());
    });

    it('starts over for a cursor it cannot use', async () => {
      const { owner, base } = await ownerWithBusiness();
      await pullAll(owner, base, 'locations', 'garbage').expect(410);
      const page = await pullAll(owner, base, 'locations').expect(200);
      const [, print] = (page.body.nextCursor as string).split('.');
      await pullAll(owner, base, 'locations', `999999.${print}`).expect(410);
      await owner.get(`${base}/sync/products/changes`).expect(400);
    });
  });

  describe('feed order', () => {
    it('never numbers a write that commits later below one that committed earlier', async () => {
      const { owner, businessId } = await ownerWithBusiness();
      const db = app.get(TenantDb);
      const ctx = { businessId, userId: owner.userId, email: owner.email };
      const actor = { businessId, userId: owner.userId, deviceId: owner.deviceId };
      const entry = (name: string) => ({ entity: 'business', entityId: businessId, op: 'upsert' as const, data: { name }, version: 1, locationId: null });

      let releaseFirst!: () => void;
      const firstHolds = new Promise<void>((resolve) => (releaseFirst = resolve));
      let firstNumbered!: () => void;
      const numbered = new Promise<void>((resolve) => (firstNumbered = resolve));
      const order: string[] = [];

      const first = db.inBusiness(ctx, async (tx) => {
        await appendFeed(tx, actor, [entry('first')]);
        firstNumbered();
        await firstHolds;
        order.push('first');
      });
      await numbered;
      const second = db.inBusiness(ctx, async (tx) => {
        await appendFeed(tx, actor, [entry('second')]);
        order.push('second');
      });
      await new Promise((r) => setTimeout(r, 200));
      expect(order).toEqual([]); // the second write waits for the first's number to commit
      releaseFirst();
      await Promise.all([first, second]);
      expect(order).toEqual(['first', 'second']);

      const page = await owner.get(`/businesses/${businessId}/sync/business/changes`).expect(200);
      expect(page.body.changes.slice(-2).map((c: { data: { name: string } }) => c.data.name)).toEqual(['first', 'second']);
    });
  });
});
