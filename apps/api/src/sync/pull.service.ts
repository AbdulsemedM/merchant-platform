import { createHash } from 'node:crypto';
import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, count, eq, gt, inArray, isNull, lte, or, sql } from 'drizzle-orm';
import { canBusinessWide, canSeeCustomers, type Permission, permissionsAt } from '../access/permissions.js';
import { type BusinessRequest, loadAccess } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import { businesses, changeFeed, locations, memberships, quarantinedCommands, refreshTokens } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';

/** Entities a phone pulls (slice 2 spec §7). Later slices add theirs. */
export const SYNCED_ENTITIES = ['locations', 'business', 'products', 'prices', 'categories', 'price-levels', 'stock-balances', 'customers', 'customer-balances'] as const;
export type SyncedEntity = (typeof SYNCED_ENTITIES)[number];

/** Entities whose rows at a location need a permission there; the others need any (spec §4.7). */
const ENTITY_PERMISSIONS: Partial<Record<SyncedEntity, Permission>> = { 'stock-balances': 'stock.view' };

/** Business-wide entities that only some people may see at all (slice 6 spec §5). */
const GUARDED: ReadonlySet<SyncedEntity> = new Set(['customers', 'customer-balances']);

/**
 * What the people signed in on a phone may see, together (spec §4.7). `all`
 * when one of them works business-wide, `none` when nobody may see the entity.
 */
type Visible = { all: true } | { all: false; locationIds: string[] } | { all: false; none: true };

export interface PullPage {
  changes: { entityId: string; type: 'upsert' | 'delete'; data: unknown; version: string | null }[];
  nextCursor: string;
  hasMore: boolean;
}

@Injectable()
export class PullService {
  constructor(private readonly db: TenantDb) {}

  /**
   * One page of the entity's changes after `cursor`, filtered to what this
   * phone may see. The cursor is `<seq>.<fingerprint of what the phone may
   * see>`: when that changes, or the cursor is unreadable or ahead of the
   * feed, the answer is 410 and the phone starts over (spec §4.8).
   */
  pull(business: BusinessRequest, entity: SyncedEntity, cursor: string | undefined, limit: number): Promise<PullPage> {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [{ head }] = await tx.select({ head: businesses.feedSeq }).from(businesses).where(eq(businesses.id, businessId));
      const visible = await this.visible(tx, business, entity);
      const print = fingerprint(visible);

      let after = 0;
      if (cursor !== undefined) {
        const match = /^(\d{1,15})\.([0-9a-f]{12})$/.exec(cursor);
        if (!match || match[2] !== print || Number(match[1]) > head) throw cursorExpired();
        after = Number(match[1]);
      }

      if ('none' in visible) return { changes: [], nextCursor: `${head}.${print}`, hasMore: false };

      const where = [
        eq(changeFeed.businessId, businessId),
        eq(changeFeed.entity, entity),
        gt(changeFeed.seq, after),
        // Rows numbered above `head` belong to writes this statement can't see yet; they're for the next pull.
        lte(changeFeed.seq, head),
      ];
      if (!visible.all) {
        where.push(
          visible.locationIds.length
            ? or(isNull(changeFeed.locationId), inArray(changeFeed.locationId, visible.locationIds))!
            : isNull(changeFeed.locationId),
        );
      }
      const rows = await tx
        .select()
        .from(changeFeed)
        .where(and(...where))
        .orderBy(asc(changeFeed.seq))
        .limit(limit + 1);

      const hasMore = rows.length > limit;
      const page = rows.slice(0, limit);
      const last = hasMore ? page[page.length - 1].seq : head;
      return {
        changes: page.map((r) => ({
          entityId: r.entityId,
          type: r.op,
          data: r.data,
          version: r.version === null ? null : String(r.version),
        })),
        nextCursor: `${last}.${print}`,
        hasMore,
      };
    });
  }

  /** The feed's head, and for owners the number of quarantined commands waiting for review. */
  status(business: BusinessRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [{ head }] = await tx.select({ head: businesses.feedSeq }).from(businesses).where(eq(businesses.id, businessId));
      let quarantined: number | null = null;
      if (business.access.businessWideRole === 'owner') {
        const [{ n }] = await tx
          .select({ n: count() })
          .from(quarantinedCommands)
          .where(and(eq(quarantinedCommands.businessId, businessId), isNull(quarantinedCommands.reviewedAt)));
        quarantined = n;
      }
      return { feedSeq: head, quarantined };
    });
  }

  /**
   * The union of what the active members signed in on this phone may see:
   * everything if one of them has a business-wide role, else the locations
   * where at least one of them holds a permission: the entity's own, when it
   * has one, else any. A guarded entity is all or nothing.
   */
  private async visible(tx: Tx, business: BusinessRequest, entity: SyncedEntity): Promise<Visible> {
    const required = ENTITY_PERMISSIONS[entity];
    const { businessId } = business.ctx;
    const signedIn = tx
      .select({ userId: refreshTokens.userId })
      .from(refreshTokens)
      .where(
        and(
          eq(refreshTokens.deviceId, business.actor.deviceId!),
          isNull(refreshTokens.revokedAt),
          gt(refreshTokens.expiresAt, sql`now()`),
        ),
      );
    const people = await tx
      .select()
      .from(memberships)
      .where(
        and(
          eq(memberships.businessId, businessId),
          eq(memberships.status, 'active'),
          or(inArray(memberships.userId, signedIn), eq(memberships.userId, business.carrierUserId)),
        ),
      );
    if (GUARDED.has(entity)) {
      for (const m of people) if (canSeeCustomers(await loadAccess(tx, businessId, m))) return { all: true };
      return { all: false, none: true };
    }
    if (!required && people.some((m) => m.businessWideRole)) return { all: true };
    const ids = new Set<string>();
    for (const m of people) {
      const access = await loadAccess(tx, businessId, m);
      if (required && canBusinessWide(access, required)) return { all: true };
      for (const { locationId } of access.locations) {
        const held = permissionsAt(access, locationId);
        if (required ? held.has(required) : held.size > 0) ids.add(locationId);
      }
    }
    // Only locations that still exist: a fingerprint must not change because of a stale assignment.
    if (ids.size === 0) return { all: false, locationIds: [] };
    const existing = await tx
      .select({ id: locations.id })
      .from(locations)
      .where(and(eq(locations.businessId, businessId), inArray(locations.id, [...ids])));
    return { all: false, locationIds: existing.map((l) => l.id).sort() };
  }
}

/** 12 hex characters of SHA-256 over what the phone may see. */
export function fingerprint(visible: Visible): string {
  const text = visible.all ? '*' : 'none' in visible ? '-' : visible.locationIds.join(',');
  return createHash('sha256').update(text).digest('hex').slice(0, 12);
}

function cursorExpired() {
  return new AppError(HttpStatus.GONE, 'cursor_expired', 'Start the sync of this data over.');
}
