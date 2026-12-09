import {
  type CanActivate,
  createParamDecorator,
  type ExecutionContext,
  HttpStatus,
  Injectable,
  SetMetadata,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { and, eq, max, sql } from 'drizzle-orm';
import { z } from 'zod';
import { type MembershipAccess, type Permission, can } from '../access/permissions.js';
import type { AuthUser } from '../auth/jwt-auth.provider.js';
import { AppError } from '../common/app-error.js';
import { businessDevices, membershipLocations, memberships, permissionOverrides, refreshTokens } from '../database/schema.js';
import { type BusinessContext, TenantDb, type Tx } from '../database/tenant-db.js';
import type { Actor } from './audit.js';

/** What a request under `/businesses/:bid` knows about its caller. */
export interface BusinessRequest {
  /** For `TenantDb.inBusiness`. */
  ctx: BusinessContext;
  /**
   * Who made the change: the `X-Actor-Id` person when a shared phone sends
   * someone else's queued work (slice 2 spec §4.1), else the caller. For
   * `audit()` and the change feed.
   */
  actor: Actor;
  /** The signed-in person whose token carried the request. */
  carrierUserId: string;
  /** The actor's membership. */
  membershipId: string;
  /** The actor's roles and permissions. Route permissions are checked against these. */
  access: MembershipAccess;
  /** False when the actor was deactivated (commands from them are quarantined). */
  actorActive: boolean;
  /** This device's per-business number (`D03` → 3). */
  deviceCode: number;
}

const PERMISSION_KEY = 'business:permission';

/** The caller needs this permission at some location (or business-wide) to call the route. */
export const RequirePermission = (permission: Permission) => SetMetadata(PERMISSION_KEY, permission);

const ACCEPTS_ACTOR_KEY = 'business:accepts-actor';

/**
 * Marks a write that phones send through sync, where `X-Actor-Id` may name
 * someone other than the caller (slice 2 spec §4.1). Elsewhere the header is
 * refused, so it can't be used to act as another person in administration.
 */
export const AcceptsActor = () => SetMetadata(ACCEPTS_ACTOR_KEY, true);

/** The `BusinessRequest` resolved by `BusinessAccessGuard`. */
export const CurrentBusiness = createParamDecorator(
  (_: unknown, context: ExecutionContext) => context.switchToHttp().getRequest<{ business: BusinessRequest }>().business,
);

const uuidParam = z.uuid();

/** Loads a member's roles, locations and personal changes. */
export async function loadAccess(tx: Tx, businessId: string, membership: typeof memberships.$inferSelect): Promise<MembershipAccess> {
  const [locs, overrides] = await Promise.all([
    tx
      .select({ locationId: membershipLocations.locationId, role: membershipLocations.role })
      .from(membershipLocations)
      .where(and(eq(membershipLocations.businessId, businessId), eq(membershipLocations.membershipId, membership.id))),
    tx
      .select({ permission: permissionOverrides.permission, granted: permissionOverrides.granted })
      .from(permissionOverrides)
      .where(and(eq(permissionOverrides.businessId, businessId), eq(permissionOverrides.membershipId, membership.id))),
  ]);
  return { status: membership.status, businessWideRole: membership.businessWideRole, locations: locs, overrides };
}

/**
 * Gives a device its per-business code the first time it's used there
 * (slice 1 spec §4.11). Returns the code, or null if the device was revoked.
 */
export async function ensureDeviceCode(tx: Tx, businessId: string, deviceId: string): Promise<number | null> {
  const find = () =>
    tx
      .select()
      .from(businessDevices)
      .where(and(eq(businessDevices.businessId, businessId), eq(businessDevices.deviceId, deviceId)));
  let [row] = await find();
  if (!row) {
    // Serialize code assignment per business so two new devices can't take the same number.
    await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${'device-code:' + businessId}))`);
    [row] = await find();
    if (!row) {
      const [{ top }] = await tx
        .select({ top: max(businessDevices.code) })
        .from(businessDevices)
        .where(eq(businessDevices.businessId, businessId));
      [row] = await tx
        .insert(businessDevices)
        .values({ businessId, deviceId, code: (top ?? 0) + 1 })
        .returning();
    }
  }
  return row.revokedAt ? null : row.code;
}

/**
 * Guards every `/businesses/:bid/...` route: the caller must be an active
 * member, from a device that hasn't been revoked there, holding the route's
 * permission if it declares one. A business the caller doesn't belong to is a
 * 404, so its existence isn't revealed.
 */
@Injectable()
export class BusinessAccessGuard implements CanActivate {
  constructor(
    private readonly db: TenantDb,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context
      .switchToHttp()
      .getRequest<{
        params: Record<string, string>;
        headers: Record<string, string | undefined>;
        user?: AuthUser | null;
        business?: BusinessRequest;
      }>();
    // Set by the global authentication guard, which runs first. (AuthenticationContext is empty in guards.)
    const user = request.user;
    if (!user) throw new AppError(HttpStatus.UNAUTHORIZED, 'unauthorized', 'Sign in first.');
    const parsed = uuidParam.safeParse(request.params.bid);
    if (!parsed.success) throw notFound();
    const businessId = parsed.data;
    const ctx: BusinessContext = { businessId, userId: user.id, email: user.email };
    const actorHeader = request.headers['x-actor-id'];
    const actorId = actorHeader && actorHeader !== user.id ? actorHeader : null;
    if (actorId && !this.reflector.getAllAndOverride<boolean>(ACCEPTS_ACTOR_KEY, [context.getHandler(), context.getClass()])) {
      throw new AppError(HttpStatus.BAD_REQUEST, 'actor_not_accepted', 'X-Actor-Id is only accepted on sync writes.');
    }

    const result = await this.db.inBusiness(ctx, async (tx) => {
      const [membership] = await tx
        .select()
        .from(memberships)
        .where(and(eq(memberships.businessId, businessId), eq(memberships.userId, user.id)));
      if (!membership) return { kind: 'not_member' as const };
      if (membership.status !== 'active') return { kind: 'inactive' as const };
      const deviceCode = await ensureDeviceCode(tx, businessId, user.deviceId);
      if (deviceCode === null) return { kind: 'device_revoked' as const };
      if (!actorId) {
        return { kind: 'ok' as const, membership, deviceCode, access: await loadAccess(tx, businessId, membership) };
      }
      const actor = await findActor(tx, businessId, actorId, user.deviceId);
      if (!actor) return { kind: 'actor_not_on_device' as const };
      return { kind: 'ok' as const, membership: actor, deviceCode, access: await loadAccess(tx, businessId, actor) };
    });

    if (result.kind === 'not_member') throw notFound();
    if (result.kind === 'inactive') {
      throw new AppError(HttpStatus.FORBIDDEN, 'access_removed', 'Your access to this business was removed.');
    }
    if (result.kind === 'device_revoked') {
      throw new AppError(HttpStatus.FORBIDDEN, 'device_revoked', 'This phone was removed from this business.');
    }
    if (result.kind === 'actor_not_on_device') {
      throw new AppError(HttpStatus.FORBIDDEN, 'actor_not_on_device', 'That person has never signed in on this phone.');
    }
    const actorActive = result.membership.status === 'active';

    const required = this.reflector.getAllAndOverride<Permission | undefined>(PERMISSION_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (required && !actorActive) {
      throw new AppError(HttpStatus.FORBIDDEN, 'access_removed', "This person's access to this business was removed.");
    }
    if (required && !can(result.access, required)) {
      throw new AppError(HttpStatus.FORBIDDEN, 'permission_denied', 'You do not have permission to do this.', {
        permission: required,
      });
    }

    request.business = {
      ctx,
      actor: { businessId, userId: actorId ?? user.id, deviceId: user.deviceId },
      carrierUserId: user.id,
      membershipId: result.membership.id,
      access: result.access,
      actorActive,
      deviceCode: result.deviceCode,
    };
    return true;
  }
}

/**
 * The actor named by `X-Actor-Id`, if they belong to the business (in any
 * status) and have signed in on this phone at least once (slice 2 spec §4.2).
 */
async function findActor(tx: Tx, businessId: string, userId: string, deviceId: string) {
  if (!uuidParam.safeParse(userId).success) return null;
  const [membership] = await tx
    .select()
    .from(memberships)
    .where(and(eq(memberships.businessId, businessId), eq(memberships.userId, userId)));
  if (!membership || membership.status === 'invited') return null;
  const [session] = await tx
    .select({ id: refreshTokens.id })
    .from(refreshTokens)
    .where(and(eq(refreshTokens.userId, userId), eq(refreshTokens.deviceId, deviceId)))
    .limit(1);
  return session ? membership : null;
}

function notFound() {
  return new AppError(HttpStatus.NOT_FOUND, 'business_not_found', 'Business not found.');
}
