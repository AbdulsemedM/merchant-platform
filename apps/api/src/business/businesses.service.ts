import { HttpStatus, Injectable } from '@nestjs/common';
import { and, eq, inArray, sql } from 'drizzle-orm';
import { v7 as uuid } from 'uuid';
import { permissionsAt } from '../access/permissions.js';
import type { AuthUser } from '../auth/jwt-auth.provider.js';
import { normalizePhone } from '../auth/identifier.js';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation } from '../database/errors.js';
import { type Business, businesses, customerPayments, locations, memberships, quarantinedCommands, saleReturns, sales } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { audit } from './audit.js';
import { type BusinessRequest, ensureDeviceCode } from './business-access.js';
import type { CreateBusinessBody, UpdateBusinessBody } from './business.schemas.js';
import { locationFeed, versionConflict } from './locations.service.js';
import { appendFeed, etag, idempotent, type WriteRequest } from '../sync/write.js';
import { formatDeviceCode, suggestLocationCode } from './location-code.js';
import { seedPriceLevels } from '../catalog/lists.service.js';

export const toBusinessResponse = (b: Business) => ({
  id: b.id,
  name: b.name,
  type: b.type,
  phone: b.phone,
  city: b.city,
  address: b.address,
  tin: b.tin,
  lockAfterMinutes: b.lockAfterMinutes,
  pricesPerLocation: b.pricesPerLocation,
  tax: b.taxName === null || b.taxRateBp === null ? null : { name: b.taxName, rateBp: b.taxRateBp, included: b.taxIncluded },
  version: b.version,
});

/** The business row's change-feed entry: business-wide, so every phone in the business pulls it. */
export const businessFeed = (b: Business) => ({
  entity: 'business',
  entityId: b.id,
  op: 'upsert' as const,
  data: toBusinessResponse(b),
  version: b.version,
  locationId: null,
});

@Injectable()
export class BusinessesService {
  constructor(private readonly db: TenantDb) {}

  /**
   * Creates a business with its first location, the caller as owner, and this
   * device's code, in one transaction (slice 1 spec §3.1 step 5). Repeating
   * the call with the same id returns the business instead of failing.
   */
  async create(user: AuthUser, body: CreateBusinessBody) {
    const phone = body.phone ? normalizePhone(body.phone) : user.phone;
    if (!phone) {
      throw new AppError(HttpStatus.BAD_REQUEST, 'phone_required', 'Enter the business phone number (09… or 07…).');
    }
    const ctx = { businessId: body.id, userId: user.id, email: user.email };
    const actor = { businessId: body.id, userId: user.id, deviceId: user.deviceId };

    try {
      return await this.createInTx(ctx, actor, user, body, phone);
    } catch (error) {
      // Client-generated ids that collide with another business's rows (RLS hides them, the key doesn't).
      if (isUniqueViolation(error)) throw new AppError(HttpStatus.CONFLICT, 'id_conflict', 'Use a new id.');
      throw error;
    }
  }

  private createInTx(
    ctx: { businessId: string; userId: string; email: string },
    actor: { businessId: string; userId: string; deviceId: string },
    user: AuthUser,
    body: CreateBusinessBody,
    phone: string,
  ) {
    return this.db.inBusiness(ctx, async (tx) => {
      const [existing] = await tx.select().from(businesses).where(eq(businesses.id, body.id));
      if (existing) {
        if (existing.createdBy !== user.id) throw new AppError(HttpStatus.CONFLICT, 'id_conflict', 'Use a new id.');
        return { created: false, business: toBusinessResponse(existing) };
      }

      const [business] = await tx
        .insert(businesses)
        .values({
          id: body.id,
          businessId: body.id,
          name: body.name,
          type: body.type,
          phone,
          city: body.city,
          address: body.address,
          tin: body.tin,
          createdBy: user.id,
        })
        .returning();
      const loc = body.firstLocation;
      const [location] = await tx
        .insert(locations)
        .values({
          id: loc.id,
          businessId: body.id,
          kind: loc.kind,
          name: loc.name,
          code: loc.code ?? suggestLocationCode(loc.name, loc.kind, []),
          canSell: loc.kind === 'shop',
        })
        .returning();
      const [membership] = await tx
        .insert(memberships)
        .values({
          id: uuid(),
          businessId: body.id,
          userId: user.id,
          invitedEmail: user.email,
          invitedName: user.name,
          status: 'active',
          businessWideRole: 'owner',
          invitedBy: user.id,
        })
        .returning();
      await ensureDeviceCode(tx, body.id, user.deviceId);

      await audit(tx, actor, 'business.create', 'business', business.id, null, business);
      await audit(tx, actor, 'location.create', 'location', location.id, null, location);
      await appendFeed(tx, actor, [businessFeed(business), locationFeed(location)]);
      await audit(tx, actor, 'member.create', 'membership', membership.id, null, membership);
      await seedPriceLevels(tx, actor);
      return { created: true, business: toBusinessResponse(business) };
    });
  }

  /** The switcher: businesses the user is an active member of, plus pending invitations. */
  async listMine(user: AuthUser) {
    return this.db.asUser({ userId: user.id, email: user.email }, async (tx) => {
      const rows = await tx
        .select()
        .from(memberships)
        .where(inArray(memberships.status, ['active', 'invited']));
      const mine = rows.filter((m) => (m.status === 'active' ? m.userId === user.id : m.invitedEmail === user.email));
      const ids = [...new Set(mine.map((m) => m.businessId))];
      const found = ids.length ? await tx.select().from(businesses).where(inArray(businesses.id, ids)) : [];
      const byId = new Map(found.map((b) => [b.id, b]));
      return {
        businesses: mine
          .filter((m) => m.status === 'active' && byId.has(m.businessId))
          .map((m) => ({ business: toBusinessResponse(byId.get(m.businessId)!), membershipId: m.id, role: m.businessWideRole })),
        invitations: mine
          .filter((m) => m.status === 'invited' && byId.has(m.businessId))
          .map((m) => ({
            membershipId: m.id,
            businessId: m.businessId,
            businessName: byId.get(m.businessId)!.name,
            invitedName: m.invitedName,
          })),
      };
    });
  }

  /** Accepts an invitation sent to the caller's verified email (slice 1 spec §3.2 step 5). */
  async acceptInvitation(user: AuthUser, membershipId: string) {
    const [invitation] = await this.db.asUser({ userId: user.id, email: user.email }, (tx) =>
      tx
        .select()
        .from(memberships)
        .where(and(eq(memberships.id, membershipId), eq(memberships.status, 'invited'), eq(memberships.invitedEmail, user.email))),
    );
    if (!invitation) throw new AppError(HttpStatus.NOT_FOUND, 'invitation_not_found', 'Invitation not found.');

    const businessId = invitation.businessId;
    const actor = { businessId, userId: user.id, deviceId: user.deviceId };
    try {
      return await this.db.inBusiness({ businessId, userId: user.id, email: user.email }, async (tx) => {
        const [accepted] = await tx
          .update(memberships)
          .set({ userId: user.id, status: 'active', invitedName: invitation.invitedName ?? user.name })
          .where(and(eq(memberships.id, membershipId), eq(memberships.businessId, businessId), eq(memberships.status, 'invited')))
          .returning();
        if (!accepted) throw new AppError(HttpStatus.NOT_FOUND, 'invitation_not_found', 'Invitation not found.');
        await ensureDeviceCode(tx, businessId, user.deviceId);
        await audit(tx, actor, 'member.accept', 'membership', accepted.id, invitation, accepted);
        const [business] = await tx.select().from(businesses).where(eq(businesses.id, businessId));
        return { business: toBusinessResponse(business), membershipId: accepted.id };
      });
    } catch (error) {
      if (isUniqueViolation(error)) {
        throw new AppError(HttpStatus.CONFLICT, 'already_member', 'You are already a member of this business.');
      }
      throw error;
    }
  }

  /** The caller's own roles and effective permissions, for the app's offline cache. */
  async access(business: BusinessRequest) {
    const { access } = business;
    const { locationIds, lockAfterMinutes, lastNumber } = await this.db.inBusiness(business.ctx, async (tx) => {
      const rows = await tx
        .select({ id: locations.id })
        .from(locations)
        .where(and(eq(locations.businessId, business.ctx.businessId), eq(locations.active, true)));
      const [b] = await tx
        .select({ lockAfterMinutes: businesses.lockAfterMinutes })
        .from(businesses)
        .where(eq(businesses.id, business.ctx.businessId));
      return {
        locationIds: rows.map((r) => r.id),
        lockAfterMinutes: b.lockAfterMinutes,
        lastNumber: await highestCounter(tx, business.ctx.businessId, business.actor.deviceId),
      };
    });
    const permissionsByLocation: Record<string, string[]> = {};
    for (const id of locationIds) {
      const perms = [...permissionsAt(access, id)];
      if (perms.length) permissionsByLocation[id] = perms;
    }
    return {
      membershipId: business.membershipId,
      businessWideRole: access.businessWideRole,
      locations: access.locations,
      overrides: access.overrides,
      permissionsByLocation,
      deviceCode: formatDeviceCode(business.deviceCode),
      lastNumber,
      lockAfterMinutes,
    };
  }

  /** What only an owner changes (the route requires `business.owner`): the business's details, lock time, prices by location, tax. */
  async update(business: BusinessRequest, body: UpdateBusinessBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    const phone = body.phone === undefined ? undefined : normalizePhone(body.phone);
    if (phone === null) {
      throw new AppError(HttpStatus.BAD_REQUEST, 'invalid_phone', 'Enter an Ethiopian mobile number (09… or 07…).');
    }
    const baseVersion = write.baseVersion ?? body.version;
    return this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
      const where = eq(businesses.id, businessId);
      const [before] = await tx.select().from(businesses).where(where).for('update');
      if (baseVersion !== undefined && baseVersion !== before.version) {
        throw versionConflict(before.version, toBusinessResponse(before));
      }
      const [after] = await tx
        .update(businesses)
        .set({
          name: body.name,
          phone,
          city: body.city,
          address: body.address,
          tin: body.tin,
          lockAfterMinutes: body.lockAfterMinutes,
          pricesPerLocation: body.pricesPerLocation,
          ...(body.tax === undefined
            ? {}
            : body.tax === null
              ? { taxName: null, taxRateBp: null }
              : { taxName: body.tax.name, taxRateBp: body.tax.rateBp, taxIncluded: body.tax.included }),
          version: sql`${businesses.version} + 1`,
        })
        .where(where)
        .returning();
      await audit(tx, business.actor, 'business.update', 'business', businessId, toBusinessResponse(before), toBusinessResponse(after));
      await appendFeed(tx, business.actor, [businessFeed(after)]);
      return { status: 200, body: toBusinessResponse(after), headers: { ETag: etag(after.version) } };
    }));
  }

}

/** The highest counter the phone has used in a number here, held-back commands included: it goes on from there (slice 5 spec §4.5). */
async function highestCounter(tx: Tx, businessId: string, deviceId: string | null): Promise<number> {
  if (deviceId === null) return 0;
  const [row] = await tx
    .select({
      last: sql<string>`greatest(
        (select coalesce(max(${sales.counter}), 0) from ${sales} where ${sales.businessId} = ${businessId} and ${sales.deviceId} = ${deviceId}),
        (select coalesce(max(${saleReturns.counter}), 0) from ${saleReturns} where ${saleReturns.businessId} = ${businessId} and ${saleReturns.deviceId} = ${deviceId}),
        (select coalesce(max(${customerPayments.counter}), 0) from ${customerPayments} where ${customerPayments.businessId} = ${businessId} and ${customerPayments.deviceId} = ${deviceId}),
        (select coalesce(max(split_part(${quarantinedCommands.body} ->> 'number', '-', 3)::bigint), 0) from ${quarantinedCommands}
          where ${quarantinedCommands.businessId} = ${businessId} and ${quarantinedCommands.deviceId} = ${deviceId}
            and ${quarantinedCommands.entity} in ('sales', 'sale-returns', 'customer-payments')))`,
    })
    .from(businesses)
    .where(eq(businesses.id, businessId));
  return Number(row.last);
}
