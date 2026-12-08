import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, eq, sql } from 'drizzle-orm';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation, pgConstraint } from '../database/errors.js';
import { type Location, locations } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { audit } from './audit.js';
import type { BusinessRequest } from './business-access.js';
import type { CreateLocationBody, UpdateLocationBody } from './business.schemas.js';
import { suggestLocationCode } from './location-code.js';

export const toLocationResponse = (l: Location) => ({
  id: l.id,
  kind: l.kind,
  name: l.name,
  code: l.code,
  canSell: l.canSell,
  active: l.active,
  version: l.version,
});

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

  /** Creates a location. Repeating the call with the same id returns it. */
  async create(business: BusinessRequest, body: CreateLocationBody) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, async (tx) => {
        const [existing] = await tx
          .select()
          .from(locations)
          .where(and(eq(locations.id, body.id), eq(locations.businessId, businessId)));
        if (existing) return { created: false, location: toLocationResponse(existing) };

        const code = body.code ?? suggestLocationCode(body.name, body.kind, await this.takenCodes(tx, businessId));
        const [location] = await tx
          .insert(locations)
          .values({ id: body.id, businessId, kind: body.kind, name: body.name, code, canSell: body.canSell ?? body.kind === 'shop' })
          .returning();
        await audit(tx, business.actor, 'location.create', 'location', location.id, null, location);
        return { created: true, location: toLocationResponse(location) };
      });
    } catch (error) {
      throw await this.mapConflict(error, business, body.name, body.kind);
    }
  }

  async update(business: BusinessRequest, locationId: string, body: UpdateLocationBody) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, async (tx) => {
        const where = and(eq(locations.id, locationId), eq(locations.businessId, businessId));
        const [before] = await tx.select().from(locations).where(where).for('update');
        if (!before) throw new AppError(HttpStatus.NOT_FOUND, 'location_not_found', 'Location not found.');
        if (body.version !== undefined && body.version !== before.version) throw versionConflict(before.version);
        // Codes appear in transaction numbers; once sales exist (slice 5) a used code becomes fixed.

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
        return toLocationResponse(after);
      });
    } catch (error) {
      throw await this.mapConflict(error, business, body.name ?? 'location', 'shop');
    }
  }

  private async takenCodes(tx: Tx, businessId: string) {
    const rows = await tx.select({ code: locations.code }).from(locations).where(eq(locations.businessId, businessId));
    return rows.map((r) => r.code);
  }

  /** A taken code is a 409 with a free suggestion; an id clash with another business is a 409 too. */
  private async mapConflict(error: unknown, business: BusinessRequest, name: string, kind: 'shop' | 'warehouse') {
    if (!isUniqueViolation(error)) return error;
    if (pgConstraint(error) === 'locations_business_code_key') {
      const taken = await this.db.inBusiness(business.ctx, (tx) => this.takenCodes(tx, business.ctx.businessId));
      return new AppError(HttpStatus.CONFLICT, 'location_code_taken', 'Another location uses this code.', {
        suggestion: suggestLocationCode(name, kind, taken),
      });
    }
    return new AppError(HttpStatus.CONFLICT, 'id_conflict', 'Use a new id.');
  }
}

export function versionConflict(current: number) {
  return new AppError(HttpStatus.PRECONDITION_FAILED, 'version_conflict', 'Someone else changed this. Reload and try again.', {
    currentVersion: current,
  });
}
