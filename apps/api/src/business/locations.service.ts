import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, eq, sql } from 'drizzle-orm';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation, pgConstraint } from '../database/errors.js';
import { customerPayments, type Location, locations, sales } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { audit } from './audit.js';
import type { BusinessRequest } from './business-access.js';
import type { CreateLocationBody, UpdateLocationBody } from './business.schemas.js';
import { suggestLocationCode } from './location-code.js';
import { appendFeed, etag, idempotent, type WriteRequest, type WriteResult } from '../sync/write.js';
import type { Actor } from './audit.js';

export const toLocationResponse = (l: Location) => ({
  id: l.id,
  kind: l.kind,
  name: l.name,
  code: l.code,
  canSell: l.canSell,
  active: l.active,
  version: l.version,
});

export type LocationResponse = ReturnType<typeof toLocationResponse>;

/** A location's change-feed row. A location belongs to itself, so pulls filter it by its own id. */
export const locationFeed = (l: Location) => ({
  entity: 'locations',
  entityId: l.id,
  op: 'upsert' as const,
  data: toLocationResponse(l),
  version: l.version,
  locationId: l.id,
});

const answer = (status: number, l: Location): WriteResult<LocationResponse> => ({
  status,
  body: toLocationResponse(l),
  headers: { ETag: etag(l.version) },
});

export async function recordLocationWrite(tx: Tx, actor: Actor, l: Location) {
  await appendFeed(tx, actor, [locationFeed(l)]);
}

@Injectable()
export class LocationsService {
  constructor(private readonly db: TenantDb) {}

  list(business: BusinessRequest) {
    return this.db.inBusiness(business.ctx, async (tx) => {
      const rows = await tx
        .select()
        .from(locations)
        .where(eq(locations.businessId, business.ctx.businessId))
        .orderBy(asc(locations.createdAt));
      return rows.map(toLocationResponse);
    });
  }

  /** Creates a location: 201, or 200 with the location when its id already exists (a retry). */
  async create(business: BusinessRequest, body: CreateLocationBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const [existing] = await tx
          .select()
          .from(locations)
          .where(and(eq(locations.id, body.id), eq(locations.businessId, businessId)));
        if (existing) return answer(200, existing);

        const code = body.code ?? suggestLocationCode(body.name, body.kind, await this.takenCodes(tx, businessId));
        const [location] = await tx
          .insert(locations)
          .values({ id: body.id, businessId, kind: body.kind, name: body.name, code, canSell: body.canSell ?? body.kind === 'shop' })
          .returning();
        await audit(tx, business.actor, 'location.create', 'location', location.id, null, location);
        await recordLocationWrite(tx, business.actor, location);
        return answer(201, location);
      }));
    } catch (error) {
      throw await this.mapConflict(error, business, body.name, body.kind);
    }
  }

  /** The base version comes from `If-Match` (sync) or the body (older clients). A stale one is a 412. */
  async update(business: BusinessRequest, locationId: string, body: UpdateLocationBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    const baseVersion = write.baseVersion ?? body.version;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const where = and(eq(locations.id, locationId), eq(locations.businessId, businessId));
        const [before] = await tx.select().from(locations).where(where).for('update');
        if (!before) throw new AppError(HttpStatus.NOT_FOUND, 'location_not_found', 'Location not found.');
        if (baseVersion !== undefined && baseVersion !== before.version) {
          throw versionConflict(before.version, toLocationResponse(before));
        }
        // Codes appear in sale numbers: once used, a code is fixed (slice 5 spec §4.5).
        if (body.code !== undefined && body.code !== before.code) {
          const [used] = await tx
            .select({ id: sales.id })
            .from(sales)
            .where(and(eq(sales.businessId, businessId), eq(sales.locationId, locationId)))
            .limit(1);
          const [received] = await tx
            .select({ id: customerPayments.id })
            .from(customerPayments)
            .where(and(eq(customerPayments.businessId, businessId), eq(customerPayments.locationId, locationId)))
            .limit(1);
          if (used || received) throw new AppError(HttpStatus.UNPROCESSABLE_ENTITY, 'location_code_used', 'Sales already use this code.');
        }

        const [after] = await tx
          .update(locations)
          .set({
            name: body.name,
            code: body.code,
            canSell: body.canSell,
            active: body.active,
            version: sql`${locations.version} + 1`,
          })
          .where(where)
          .returning();
        await audit(tx, business.actor, 'location.update', 'location', after.id, before, after);
        await recordLocationWrite(tx, business.actor, after);
        return answer(200, after);
      }));
    } catch (error) {
      throw await this.mapConflict(error, business, body.name ?? 'location', 'shop');
    }
  }

  private async takenCodes(tx: Tx, businessId: string) {
    const rows = await tx.select({ code: locations.code }).from(locations).where(eq(locations.businessId, businessId));
    return rows.map((r) => r.code);
  }

  /**
   * A taken code is a 422 with a free suggestion; an id clash with another
   * business is a 422 too. Not 409: sync treats 409 as an edit conflict, and
   * these are rules the phone can't fix by retrying (slice 2 spec §5).
   */
  private async mapConflict(error: unknown, business: BusinessRequest, name: string, kind: 'shop' | 'warehouse') {
    if (!isUniqueViolation(error)) return error;
    if (pgConstraint(error) === 'locations_business_code_key') {
      const taken = await this.db.inBusiness(business.ctx, (tx) => this.takenCodes(tx, business.ctx.businessId));
      return new AppError(HttpStatus.UNPROCESSABLE_ENTITY, 'location_code_taken', 'Another location uses this code.', {
        suggestion: suggestLocationCode(name, kind, taken),
      });
    }
    return new AppError(HttpStatus.UNPROCESSABLE_ENTITY, 'id_conflict', 'Use a new id.');
  }
}

/** 412 with the current version and, when given, the current state, so the phone can resolve it (slice 2 spec §4.9). */
export function versionConflict(current: number, state?: unknown) {
  return new AppError(HttpStatus.PRECONDITION_FAILED, 'version_conflict', 'Someone else changed this. Reload and try again.', {
    currentVersion: current,
    ...(state === undefined ? {} : { current: state }),
  });
}
