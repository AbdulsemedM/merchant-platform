import { Test } from '@nestjs/testing';
import type { TestingModule } from '@nestjs/testing';
import { eq, sql } from 'drizzle-orm';
import { v7 as uuid } from 'uuid';
import { AppModule } from '../src/app.module.js';
import { auditLog, businesses, locations, membershipLocations, memberships, users } from '../src/database/schema.js';
import { TenantDb } from '../src/database/tenant-db.js';

/** Postgres error code anywhere in Drizzle's cause chain. */
async function pgCode(promise: Promise<unknown>): Promise<string | undefined> {
  try {
    await promise;
  } catch (error) {
    for (let e = error as { code?: string; cause?: unknown } | undefined; e; e = e.cause as typeof e) {
      if (typeof e.code === 'string' && /^[0-9A-Z]{5}$/.test(e.code)) return e.code;
    }
    throw error;
  }
  return undefined;
}

describe('Row-level security (e2e, real database)', () => {
  let moduleRef: TestingModule;
  let db: TenantDb;

  // Two owners, each with their own business and shop.
  const alice = { userId: uuid(), email: `alice-${uuid()}@example.com` };
  const bob = { userId: uuid(), email: `bob-${uuid()}@example.com` };
  const bizA = uuid();
  const bizB = uuid();
  const shopA = uuid();
  const shopB = uuid();
  const inA = { ...alice, businessId: bizA };
  const inB = { ...bob, businessId: bizB };

  async function seedBusiness(ctx: typeof inA, shopId: string) {
    await db.inBusiness(ctx, async (tx) => {
      await tx.insert(businesses).values({
        id: ctx.businessId,
        businessId: ctx.businessId,
        name: 'Test business',
        phone: '+251911000000',
        createdBy: ctx.userId,
      });
      await tx.insert(locations).values({
        id: shopId,
        businessId: ctx.businessId,
        kind: 'shop',
        name: 'Main shop',
        code: 'MS1',
        canSell: true,
      });
      await tx.insert(memberships).values({
        id: uuid(),
        businessId: ctx.businessId,
        userId: ctx.userId,
        invitedEmail: ctx.email,
        status: 'active',
        businessWideRole: 'owner',
      });
    });
  }

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    await moduleRef.init();
    db = moduleRef.get(TenantDb);
    await db.anonymous((tx) =>
      tx.insert(users).values([
        { id: alice.userId, email: alice.email },
        { id: bob.userId, email: bob.email },
      ]),
    );
    await seedBusiness(inA, shopA);
    await seedBusiness(inB, shopB);
  });

  afterAll(async () => {
    await moduleRef.close();
  });

  it('runs as app_user, not the connecting role', async () => {
    const [row] = await db.anonymous((tx) => tx.execute<{ current_user: string }>(sql`select current_user`)).then((r) => r.rows);
    expect(row.current_user).toBe('app_user');
  });

  it("shows a business only its own rows", async () => {
    const rows = await db.inBusiness(inA, (tx) => tx.select().from(locations));
    expect(rows.map((r) => r.id)).toEqual([shopA]);
    const found = await db.inBusiness(inA, (tx) => tx.select().from(businesses).where(eq(businesses.id, bizB)));
    expect(found).toEqual([]);
  });

  it("rejects writing into another business", async () => {
    const code = await pgCode(
      db.inBusiness(inA, (tx) =>
        tx.insert(locations).values({ id: uuid(), businessId: bizB, kind: 'shop', name: 'x', code: 'X1', canSell: true }),
      ),
    );
    expect(code).toBe('42501'); // insufficient_privilege: RLS WITH CHECK
  });

  it("rejects assigning a member to another business's location", async () => {
    const [own] = await db.inBusiness(inA, (tx) => tx.select().from(memberships));
    const code = await pgCode(
      db.inBusiness(inA, (tx) =>
        tx.insert(membershipLocations).values({ businessId: bizA, membershipId: own.id, locationId: shopB, role: 'cashier' }),
      ),
    );
    expect(code).toBe('23503'); // foreign_key_violation: same-business composite key
  });

  it('shows a signed-in user only their own memberships and businesses', async () => {
    const [ms, bs] = await db.asUser(alice, async (tx) => [
      await tx.select().from(memberships),
      await tx.select().from(businesses),
    ]);
    expect(ms.every((m) => m.userId === alice.userId)).toBe(true);
    expect(bs.map((b) => b.id)).toEqual([bizA]);
  });

  it('shows pending invitations to the invited email', async () => {
    const carol = { userId: uuid(), email: `carol-${uuid()}@example.com` };
    await db.anonymous((tx) => tx.insert(users).values({ id: carol.userId, email: carol.email }));
    await db.inBusiness(inB, (tx) =>
      tx.insert(memberships).values({ id: uuid(), businessId: bizB, invitedEmail: carol.email, status: 'invited' }),
    );
    const bs = await db.asUser(carol, (tx) => tx.select().from(businesses));
    expect(bs.map((b) => b.id)).toEqual([bizB]);
  });

  it('shows nothing from tenant tables before sign-in', async () => {
    expect(await db.anonymous((tx) => tx.select().from(businesses))).toEqual([]);
    expect(await db.anonymous((tx) => tx.select().from(memberships))).toEqual([]);
  });

  it('keeps the audit log append-only', async () => {
    const id = uuid();
    await db.inBusiness(inA, (tx) =>
      tx.insert(auditLog).values({ id, businessId: bizA, actorUserId: alice.userId, action: 'test', entity: 'business', entityId: bizA }),
    );
    expect(await pgCode(db.inBusiness(inA, (tx) => tx.update(auditLog).set({ action: 'x' }).where(eq(auditLog.id, id))))).toBe('42501');
    expect(await pgCode(db.inBusiness(inA, (tx) => tx.delete(auditLog).where(eq(auditLog.id, id))))).toBe('42501');
  });

  it('rolls back the record and its audit row together', async () => {
    const shop = uuid();
    const failing = db.inBusiness(inA, async (tx) => {
      await tx.insert(locations).values({ id: shop, businessId: bizA, kind: 'warehouse', name: 'W', code: 'W1', canSell: false });
      await tx.insert(auditLog).values({ id: uuid(), businessId: bizA, actorUserId: alice.userId, action: 'location.create', entity: 'location', entityId: shop });
      throw new Error('boom');
    });
    await expect(failing).rejects.toThrow('boom');
    const left = await db.inBusiness(inA, async (tx) => [
      await tx.select().from(locations).where(eq(locations.id, shop)),
      await tx.select().from(auditLog).where(eq(auditLog.entityId, shop)),
    ]);
    expect(left).toEqual([[], []]);
  });
});
