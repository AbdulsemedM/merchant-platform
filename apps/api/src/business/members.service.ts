import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { and, asc, eq, sql } from 'drizzle-orm';
import { can, type MembershipAccess, type Permission, type Role } from '../access/permissions.js';
import type { AuthUser } from '../auth/jwt-auth.provider.js';
import { Mailer } from '../auth/mailer.js';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation, pgConstraint, pgErrorCode } from '../database/errors.js';
import { businesses, type Membership, membershipLocations, memberships, permissionOverrides } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { audit } from './audit.js';
import { type BusinessRequest, loadAccess } from './business-access.js';
import type { InviteMemberBody, UpdateMemberBody } from './business.schemas.js';
import { versionConflict } from './locations.service.js';

type Assignment = { locationId: string; role: Role };
type Override = { permission: string; granted: boolean };

const forbidden = (message: string) => new AppError(HttpStatus.FORBIDDEN, 'permission_denied', message);

/**
 * Who may change whom (slice 1 spec §4.7–4.8, §5):
 * - owners may change anyone, including making or removing owners;
 * - others need `employees.manage` at every location involved, may not touch
 *   business-wide roles or owners, may not edit themselves, and may only grant
 *   permissions they hold at those locations.
 */
export function checkManage(
  actor: MembershipAccess,
  isSelf: boolean,
  current: { businessWideRole: Role | null; locations: readonly Assignment[] } | null,
  next: { businessWideRole?: Role | null; locations?: readonly Assignment[]; overrides?: readonly Override[] },
) {
  if (can(actor, 'business.owner')) return;
  if (isSelf) throw forbidden('Ask an owner to change your own access.');
  if (current?.businessWideRole || (next.businessWideRole !== undefined && next.businessWideRole !== null)) {
    throw forbidden('Only an owner can give or change business-wide roles.');
  }
  const locationIds = new Set([...(current?.locations ?? []), ...(next.locations ?? [])].map((a) => a.locationId));
  for (const id of locationIds) {
    if (!can(actor, 'employees.manage', id)) throw forbidden('You can only manage people at your own locations.');
  }
  const targetLocations = next.locations ?? current?.locations ?? [];
  for (const o of next.overrides ?? []) {
    if (!o.granted) continue;
    for (const a of targetLocations) {
      if (!can(actor, o.permission as Permission, a.locationId)) {
        throw forbidden(`You can't give a permission you don't have (${o.permission}).`);
      }
    }
  }
}

@Injectable()
export class MembersService {
  private readonly logger = new Logger(MembersService.name);

  constructor(
    private readonly db: TenantDb,
    private readonly mailer: Mailer,
  ) {}

  async list(business: BusinessRequest) {
    return this.db.inBusiness(business.ctx, async (tx) => {
      const rows = await tx
        .select()
        .from(memberships)
        .where(eq(memberships.businessId, business.ctx.businessId))
        .orderBy(asc(memberships.createdAt));
      return Promise.all(rows.map((m) => this.toResponse(tx, business.ctx.businessId, m)));
    });
  }

  /** Invites someone by email. Repeating the call with the same id returns the invitation. */
  async invite(business: BusinessRequest, user: AuthUser, body: InviteMemberBody) {
    checkManage(business.access, false, null, body);
    const { businessId } = business.ctx;
    const result = await this.withConflicts(() =>
      this.db.inBusiness(business.ctx, async (tx) => {
        const [existing] = await tx
          .select()
          .from(memberships)
          .where(and(eq(memberships.id, body.id), eq(memberships.businessId, businessId)));
        if (existing) return { created: false, member: await this.toResponse(tx, businessId, existing) };

        const [membership] = await tx
          .insert(memberships)
          .values({
            id: body.id,
            businessId,
            invitedEmail: body.email,
            invitedName: body.name,
            status: 'invited',
            businessWideRole: body.businessWideRole ?? null,
            invitedBy: user.id,
          })
          .returning();
        await this.replaceAssignments(tx, businessId, membership.id, body.locations, body.overrides);
        const member = await this.toResponse(tx, businessId, membership);
        await audit(tx, business.actor, 'member.invite', 'membership', membership.id, null, member);
        const [b] = await tx.select({ name: businesses.name }).from(businesses).where(eq(businesses.id, businessId));
        return { created: true, member, businessName: b.name };
      }),
    );

    if (result.created) {
      this.mailer
        .sendInvitation(body.email, result.businessName!, user.name ?? user.email, user.language)
        .catch((error: unknown) => this.logger.error(`Sending an invitation failed: ${String(error)}`));
    }
    return { created: result.created, member: result.member };
  }

  async update(business: BusinessRequest, memberId: string, body: UpdateMemberBody) {
    const { businessId } = business.ctx;
    return this.withConflicts(() =>
      this.db.inBusiness(business.ctx, async (tx) => {
        const where = and(eq(memberships.id, memberId), eq(memberships.businessId, businessId));
        const [before] = await tx.select().from(memberships).where(where).for('update');
        if (!before) throw new AppError(HttpStatus.NOT_FOUND, 'member_not_found', 'Member not found.');
        if (body.version !== undefined && body.version !== before.version) throw versionConflict(before.version);

        const current = await loadAccess(tx, businessId, before);
        checkManage(business.access, before.id === business.membershipId, current, body);

        if (body.status === 'active' && !before.userId) {
          throw new AppError(HttpStatus.CONFLICT, 'not_accepted', 'This person has not accepted the invitation yet.');
        }
        const losesOwner =
          before.status === 'active' &&
          before.businessWideRole === 'owner' &&
          ((body.businessWideRole !== undefined && body.businessWideRole !== 'owner') || body.status === 'deactivated');
        if (losesOwner) await this.assertAnotherOwner(tx, businessId, before.id);

        const [after] = await tx
          .update(memberships)
          .set({
            invitedName: body.name,
            businessWideRole: body.businessWideRole,
            status: body.status,
            version: sql`${memberships.version} + 1`,
          })
          .where(where)
          .returning();
        if (body.locations || body.overrides) {
          await this.replaceAssignments(tx, businessId, after.id, body.locations, body.overrides);
        }
        const beforeResponse = this.toResponseFrom(before, current);
        const member = await this.toResponse(tx, businessId, after);
        const action = body.status && body.status !== before.status ? `member.${body.status === 'active' ? 'reactivate' : 'deactivate'}` : 'member.update';
        await audit(tx, business.actor, action, 'membership', after.id, beforeResponse, member);
        return member;
      }),
    );
  }

  /** A business always keeps at least one active owner (slice 1 spec §4.8). */
  private async assertAnotherOwner(tx: Tx, businessId: string, exceptId: string) {
    // Lock every active owner row so two concurrent demotions can't both pass.
    const owners = await tx
      .select({ id: memberships.id })
      .from(memberships)
      .where(and(eq(memberships.businessId, businessId), eq(memberships.businessWideRole, 'owner'), eq(memberships.status, 'active')))
      .for('update');
    if (!owners.some((o) => o.id !== exceptId)) {
      throw new AppError(HttpStatus.CONFLICT, 'last_owner', 'A business needs at least one owner.');
    }
  }

  private async replaceAssignments(
    tx: Tx,
    businessId: string,
    membershipId: string,
    locations?: readonly Assignment[],
    overrides?: readonly Override[],
  ) {
    if (locations) {
      await tx
        .delete(membershipLocations)
        .where(and(eq(membershipLocations.businessId, businessId), eq(membershipLocations.membershipId, membershipId)));
      if (locations.length) {
        await tx.insert(membershipLocations).values(locations.map((a) => ({ businessId, membershipId, ...a })));
      }
    }
    if (overrides) {
      await tx
        .delete(permissionOverrides)
        .where(and(eq(permissionOverrides.businessId, businessId), eq(permissionOverrides.membershipId, membershipId)));
      if (overrides.length) {
        await tx.insert(permissionOverrides).values(overrides.map((o) => ({ businessId, membershipId, ...o })));
      }
    }
  }

  private async toResponse(tx: Tx, businessId: string, m: Membership) {
    return this.toResponseFrom(m, await loadAccess(tx, businessId, m));
  }

  private toResponseFrom(m: Membership, access: MembershipAccess) {
    return {
      id: m.id,
      userId: m.userId,
      email: m.invitedEmail,
      name: m.invitedName,
      status: m.status,
      businessWideRole: m.businessWideRole,
      locations: access.locations,
      overrides: access.overrides,
      version: m.version,
    };
  }

  /** Maps constraint violations to answers a client can act on. */
  private async withConflicts<T>(fn: () => Promise<T>): Promise<T> {
    try {
      return await fn();
    } catch (error) {
      if (isUniqueViolation(error)) {
        if (pgConstraint(error) === 'memberships_business_email_key') {
          throw new AppError(HttpStatus.CONFLICT, 'member_exists', 'This email is already a member or invited.');
        }
        if (pgConstraint(error) === 'membership_locations_pkey') {
          throw new AppError(HttpStatus.BAD_REQUEST, 'duplicate_location', 'Each location can be listed once.');
        }
        if (pgConstraint(error) === 'permission_overrides_pkey') {
          throw new AppError(HttpStatus.BAD_REQUEST, 'duplicate_permission', 'Each permission can be listed once.');
        }
        throw new AppError(HttpStatus.CONFLICT, 'id_conflict', 'Use a new id.');
      }
      if (pgErrorCode(error) === '23503') {
        throw new AppError(HttpStatus.BAD_REQUEST, 'location_not_found', 'One of the locations does not exist.');
      }
      throw error;
    }
  }
}
