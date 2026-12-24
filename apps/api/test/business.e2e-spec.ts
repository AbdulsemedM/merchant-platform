import type { INestApplication } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { createTestApp, FakeMailer, randomPhone, type Session, signUp } from './helpers.js';

describe('Business admin (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();

  beforeAll(async () => {
    app = await createTestApp(mailer);
  });
  afterAll(async () => {
    await app.close();
  });

  /** An owner with a business and its first shop. */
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

  /** Invites `email` with `body`, signs them up and accepts. */
  async function join(owner: Session, base: string, body: object) {
    const email = `staff-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Staff', ...body }).expect(201);
    const person = await signUp(app, mailer, email);
    await person.post(`/invitations/${invite.body.id}/accept`).expect(200);
    return { person, memberId: invite.body.id as string };
  }

  it('creates a business with its first shop, the owner and this device; a retry returns it', async () => {
    const owner = await signUp(app, mailer);
    const businessId = uuid();
    const body = { id: businessId, name: 'Almaz Trading', firstLocation: { id: uuid(), name: 'Merkato shop' } };

    const noPhone = await owner.post('/businesses', body).expect(400);
    expect(noPhone.body.code).toBe('phone_required');

    const created = await owner.post('/businesses', { ...body, phone: '0911 000 111' }).expect(201);
    expect(created.body).toMatchObject({ id: businessId, name: 'Almaz Trading', phone: '+251911000111', version: 1 });
    await owner.post('/businesses', { ...body, phone: '0911 000 111' }).expect(200);

    const mine = await owner.get('/me/businesses').expect(200);
    expect(mine.body.businesses).toEqual([expect.objectContaining({ role: 'owner', business: expect.objectContaining({ id: businessId }) })]);

    const access = await owner.get(`/businesses/${businessId}/access`).expect(200);
    expect(access.body).toMatchObject({ businessWideRole: 'owner', deviceCode: 'D01' });
    const [shop] = (await owner.get(`/businesses/${businessId}/locations`).expect(200)).body;
    expect(shop).toMatchObject({ kind: 'shop', code: 'ME1', canSell: true });
    expect(access.body.permissionsByLocation[shop.id]).toContain('business.owner');
  });

  it('manages locations: defaults, code conflicts with a suggestion, and stale versions', async () => {
    const { owner, base } = await ownerWithBusiness();
    const warehouse = await owner.post(`${base}/locations`, { id: uuid(), kind: 'warehouse', name: 'Merkato store' }).expect(201);
    expect(warehouse.body).toMatchObject({ code: 'ME2', canSell: false });

    const clash = await owner.post(`${base}/locations`, { id: uuid(), kind: 'shop', name: 'Bole', code: 'me1' }).expect(422);
    expect(clash.body).toMatchObject({ code: 'location_code_taken', details: { suggestion: 'BO1' } });

    const updated = await owner.patch(`${base}/locations/${warehouse.body.id}`, { canSell: true, version: 1 }).expect(200);
    expect(updated.body).toMatchObject({ canSell: true, version: 2 });
    const stale = await owner.patch(`${base}/locations/${warehouse.body.id}`, { name: 'Old', version: 1 }).expect(412);
    expect(stale.body).toMatchObject({ code: 'version_conflict', details: { currentVersion: 2 } });
  });

  it('lets only an owner change the lock time; members see it in their access', async () => {
    const { owner, base, shopId } = await ownerWithBusiness();
    expect((await owner.get(`${base}/access`).expect(200)).body.lockAfterMinutes).toBe(5);

    const changed = await owner.patch(base, { lockAfterMinutes: 2, version: 1 }).expect(200);
    expect(changed.body).toMatchObject({ lockAfterMinutes: 2, version: 2 });
    expect((await owner.patch(base, { lockAfterMinutes: 10, version: 1 }).expect(412)).body.code).toBe('version_conflict');
    await owner.patch(base, { lockAfterMinutes: 0 }).expect(400);
    await owner.patch(base, { lockAfterMinutes: 61 }).expect(400);

    const { person: manager } = await join(owner, base, { locations: [{ locationId: shopId, role: 'manager' }] });
    expect((await manager.get(`${base}/access`).expect(200)).body.lockAfterMinutes).toBe(2);
    const denied = await manager.patch(base, { lockAfterMinutes: 30 }).expect(403);
    expect(denied.body).toMatchObject({ code: 'permission_denied', details: { permission: 'business.owner' } });

    const audit = await owner.get(`${base}/audit?entity=business`).expect(200);
    expect(audit.body.items[0]).toMatchObject({ action: 'business.update', before: { lockAfterMinutes: 5 }, after: { lockAfterMinutes: 2 } });
  });

  it('lets only an owner change the details on receipts; every phone pulls them', async () => {
    const { owner, base, shopId } = await ownerWithBusiness();
    const { body: before } = await owner.patch(base, { lockAfterMinutes: 5 }).expect(200);

    const details = { name: 'Almaz & Sons', city: 'Addis Ababa', address: 'Merkato, Military Tera', tin: '0012345678' };
    const changed = await owner.patch(base, { ...details, phone: '0911 22 33 44' }).expect(200);
    expect(changed.body).toEqual({ ...before, ...details, phone: '+251911223344', version: before.version + 1 });

    // Only what is given changes; null removes.
    const removed = await owner.patch(base, { tin: null }).expect(200);
    expect(removed.body).toMatchObject({ ...details, phone: '+251911223344', tin: null });

    expect((await owner.patch(base, { phone: '12345' }).expect(400)).body.code).toBe('invalid_phone');
    expect((await owner.patch(base, { phone: '' }).expect(400)).body.code).toBe('invalid_phone');
    for (const bad of [{ name: ' ' }, { name: null }, { phone: null }, { address: '' }, { tin: '1'.repeat(21) }]) {
      await owner.patch(base, bad).expect(400);
    }

    const { person: manager } = await join(owner, base, { locations: [{ locationId: shopId, role: 'manager' }] });
    await manager.patch(base, { address: 'Bole' }).expect(403);
    const pulled = await manager.get(`${base}/sync/business/changes?limit=100`).expect(200);
    expect(pulled.body.changes.at(-1).data).toMatchObject({ ...details, tin: null });
  });

  it('invites a cashier by email, who accepts and gets only their shop', async () => {
    const { owner, base, businessId, shopId } = await ownerWithBusiness();
    const email = `cashier-${uuid()}@example.com`;
    const invite = await owner
      .post(`${base}/members`, { id: uuid(), email: email.toUpperCase(), name: 'Kebede', locations: [{ locationId: shopId, role: 'cashier' }] })
      .expect(201);
    expect(invite.body).toMatchObject({ email, status: 'invited', locations: [{ locationId: shopId, role: 'cashier' }] });
    expect(mailer.invitations.findLast((i) => i.to === email)?.businessName).toBe('Almaz Trading');

    const again = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Kebede', locations: [{ locationId: shopId, role: 'cashier' }] }).expect(409);
    expect(again.body.code).toBe('member_exists');

    const cashier = await signUp(app, mailer, email);
    const pending = await cashier.get('/me/businesses').expect(200);
    expect(pending.body.invitations).toEqual([expect.objectContaining({ membershipId: invite.body.id, businessName: 'Almaz Trading' })]);
    await cashier.get(`${base}/access`).expect(404); // not a member until accepted

    await cashier.post(`/invitations/${invite.body.id}/accept`).expect(200);
    const access = await cashier.get(`${base}/access`).expect(200);
    expect(Object.keys(access.body.permissionsByLocation)).toEqual([shopId]);
    expect(access.body.permissionsByLocation[shopId]).toEqual(expect.arrayContaining(['sales.create', 'stock.view']));
    expect(access.body.deviceCode).toBe('D02');

    const denied = await cashier.post(`${base}/locations`, { id: uuid(), kind: 'shop', name: 'Bole' }).expect(403);
    expect(denied.body).toMatchObject({ code: 'permission_denied', details: { permission: 'locations.manage' } });
    await cashier.get(`${base}/members`).expect(403);
    await cashier.get(`/businesses/${uuid()}/access`).expect(404);
    expect(businessId).toBeTruthy();
  });

  it('limits managers to non-owners at their own locations and to permissions they hold', async () => {
    const { owner, base, shopId } = await ownerWithBusiness();
    const warehouseId = (await owner.post(`${base}/locations`, { id: uuid(), kind: 'warehouse', name: 'Store' }).expect(201)).body.id;
    const { person: manager, memberId: managerId } = await join(owner, base, { locations: [{ locationId: shopId, role: 'manager' }] });

    const invite = (body: object) => manager.post(`${base}/members`, { id: uuid(), email: `x-${uuid()}@example.com`, name: 'X', ...body });
    expect((await invite({ locations: [{ locationId: warehouseId, role: 'cashier' }] }).expect(403)).body.code).toBe('permission_denied');
    await invite({ businessWideRole: 'cashier' }).expect(403);
    await invite({ businessWideRole: 'owner' }).expect(403);
    await invite({ locations: [{ locationId: shopId, role: 'cashier' }], overrides: [{ permission: 'costs.view', granted: true }] }).expect(403);
    await invite({ locations: [{ locationId: shopId, role: 'cashier' }], overrides: [{ permission: 'sales.discount', granted: true }] }).expect(201);

    // No self-promotion.
    await manager.patch(`${base}/members/${managerId}`, { locations: [{ locationId: warehouseId, role: 'manager' }] }).expect(403);
  });

  it('keeps at least one active owner', async () => {
    const { owner, base } = await ownerWithBusiness();
    const ownerMemberId = (await owner.get(`${base}/access`).expect(200)).body.membershipId;
    expect((await owner.patch(`${base}/members/${ownerMemberId}`, { businessWideRole: null }).expect(409)).body.code).toBe('last_owner');
    await owner.patch(`${base}/members/${ownerMemberId}`, { status: 'deactivated' }).expect(409);

    const { memberId: secondOwnerId } = await join(owner, base, { businessWideRole: 'owner' });
    await owner.patch(`${base}/members/${ownerMemberId}`, { businessWideRole: 'manager' }).expect(200);
    // The demoted owner keeps manager rights but can no longer touch owners.
    await owner.patch(`${base}/members/${secondOwnerId}`, { status: 'deactivated' }).expect(403);
  });

  it('cuts access at once when a member is deactivated; a revoked device is refused and its members signed out', async () => {
    const { owner, base, shopId } = await ownerWithBusiness();
    const { person: cashier, memberId } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });
    const { person: keeper } = await join(owner, base, { locations: [{ locationId: shopId, role: 'storekeeper' }] });

    await owner.patch(`${base}/members/${memberId}`, { status: 'deactivated' }).expect(200);
    expect((await cashier.get(`${base}/access`).expect(403)).body.code).toBe('access_removed');
    await owner.patch(`${base}/members/${memberId}`, { status: 'active' }).expect(200);
    await cashier.get(`${base}/access`).expect(200);

    const devices = (await owner.get(`${base}/devices`).expect(200)).body as { deviceId: string; code: string; users: unknown[] }[];
    expect(devices.map((d) => d.code)).toEqual(['D01', 'D02', 'D03']);
    expect(devices.find((d) => d.deviceId === keeper.deviceId)?.users).toHaveLength(1);

    // Someone who doesn't work here, signed in on the keeper's phone.
    const outsider = await signUp(app, mailer, undefined, keeper.deviceId);

    await owner.post(`${base}/devices/${keeper.deviceId}/revoke`).expect(204);
    expect((await keeper.get(`${base}/access`).expect(403)).body.code).toBe('device_revoked');
    expect((await keeper.refresh().expect(401)).body.code).toBe('invalid_refresh_token');
    await outsider.refresh().expect(200);
    await cashier.get(`${base}/access`).expect(200);
    await cashier.refresh().expect(200);
  });

  it('names the right person in the audit log when two people share a phone', async () => {
    const { owner, base, shopId } = await ownerWithBusiness();
    const email = `partner-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Abebe', businessWideRole: 'owner' }).expect(201);
    const partner = await signUp(app, mailer, email, owner.deviceId);
    await partner.post(`/invitations/${invite.body.id}/accept`).expect(200);
    expect((await partner.get(`${base}/access`).expect(200)).body.deviceCode).toBe('D01');

    await owner.patch(`${base}/locations/${shopId}`, { name: 'Merkato main' }).expect(200);
    await partner.patch(`${base}/locations/${shopId}`, { name: 'Merkato 1' }).expect(200);

    const items = (await owner.get(`${base}/audit?limit=2`).expect(200)).body.items;
    expect(items).toMatchObject([
      { action: 'location.update', actorUserId: partner.userId, deviceId: owner.deviceId, after: { name: 'Merkato 1' } },
      { action: 'location.update', actorUserId: owner.userId, deviceId: owner.deviceId, after: { name: 'Merkato main' } },
    ]);
    const devices = (await owner.get(`${base}/devices`).expect(200)).body as { deviceId: string; users: { userId: string }[] }[];
    expect(devices).toHaveLength(1);
    expect(devices[0].users.map((u) => u.userId).sort()).toEqual([owner.userId, partner.userId].sort());
  });

  it('records every write in the audit log, readable by owners only, newest first', async () => {
    const { owner, base, shopId } = await ownerWithBusiness();
    await owner.patch(`${base}/locations/${shopId}`, { name: 'Merkato main' }).expect(200);
    const { person: cashier } = await join(owner, base, { locations: [{ locationId: shopId, role: 'cashier' }] });

    const page = await owner.get(`${base}/audit?limit=50`).expect(200);
    const actions = (page.body.items as { action: string }[]).map((i) => i.action);
    expect(actions).toEqual(['member.accept', 'member.invite', 'location.update', 'member.create', 'location.create', 'business.create']);
    const update = page.body.items[2];
    expect(update).toMatchObject({ before: { name: 'Merkato shop' }, after: { name: 'Merkato main' }, actorUserId: owner.userId, deviceId: owner.deviceId });

    const first = await owner.get(`${base}/audit?limit=2`).expect(200);
    const second = await owner.get(`${base}/audit?limit=2&before=${first.body.nextBefore}`).expect(200);
    expect(second.body.items.map((i: { action: string }) => i.action)).toEqual(['location.update', 'member.create']);

    await cashier.get(`${base}/audit`).expect(403);
  });

  it("never shows one business's data to another's owner", async () => {
    const a = await ownerWithBusiness();
    const b = await ownerWithBusiness();
    expect((await a.owner.get(`${b.base}/locations`).expect(404)).body.code).toBe('business_not_found');
    await a.owner.patch(`${b.base}/locations/${b.shopId}`, { name: 'x' }).expect(404);
    // Assigning someone to another business's location fails on the composite key.
    const res = await a.owner
      .post(`${a.base}/members`, { id: uuid(), email: `y-${uuid()}@example.com`, name: 'Y', locations: [{ locationId: b.shopId, role: 'cashier' }] })
      .expect(400);
    expect(res.body.code).toBe('location_not_found');
  });
});
