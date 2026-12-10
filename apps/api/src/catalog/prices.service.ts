import { HttpStatus, Injectable } from '@nestjs/common';
import { and, eq, sql } from 'drizzle-orm';
import { can, canBusinessWide } from '../access/permissions.js';
import { audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import { locations, priceLevels, type ProductPrice, productPrices, productUnits } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { appendFeed, idempotent, type WriteRequest } from '../sync/write.js';
import type { PutPriceBody } from './catalog.schemas.js';
import { answer, catalogFeed, checkBaseVersion, priceId, unprocessable } from './master-data.js';

export const toPriceResponse = (p: ProductPrice) => ({
  id: p.id,
  productUnitId: p.productUnitId,
  priceLevelId: p.priceLevelId,
  locationId: p.locationId,
  priceSantim: p.priceSantim,
  version: p.version,
});

/**
 * Prices (slice 3 spec §4.5). One record per unit, level and location, with
 * its id derived from those; `If-Match: 0` means "there is no price yet".
 */
@Injectable()
export class PricesService {
  constructor(private readonly db: TenantDb) {}

  put(business: BusinessRequest, id: string, body: PutPriceBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    if (id !== priceId(body.productUnitId, body.priceLevelId, body.locationId)) {
      throw unprocessable('price_id_mismatch', 'A price id is derived from its unit, level and location.');
    }
    // Business prices apply at every location, so they need the permission everywhere (§5).
    const allowed = body.locationId === null
      ? canBusinessWide(business.access, 'prices.change')
      : can(business.access, 'prices.change', body.locationId);
    if (!allowed) {
      throw new AppError(HttpStatus.FORBIDDEN, 'permission_denied', 'You do not have permission to do this.', {
        permission: 'prices.change',
        locationId: body.locationId,
      });
    }

    return this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
      await this.assertScope(tx, businessId, body);
      // Two phones setting the same price wait for each other here, then the second sees the first's version.
      await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`price:${id}`}))`);
      const [before] = await tx
        .select()
        .from(productPrices)
        .where(and(eq(productPrices.id, id), eq(productPrices.businessId, businessId)));
      checkBaseVersion(write.baseVersion, before?.version ?? 0, before ? toPriceResponse(before) : null);

      const [after] = before
        ? await tx
            .update(productPrices)
            .set({ priceSantim: body.priceSantim, updatedAt: new Date(), version: sql`${productPrices.version} + 1` })
            .where(eq(productPrices.id, id))
            .returning()
        : await tx
            .insert(productPrices)
            .values({ id, businessId, ...body })
            .returning();
      const response = toPriceResponse(after);
      await audit(tx, business.actor, 'price.set', 'price', id, before ? toPriceResponse(before) : null, response);
      // A location's price goes only to phones that may see that location (slice 2 spec §4.7).
      await appendFeed(tx, business.actor, [catalogFeed('prices', id, response, after.version, after.locationId)]);
      return answer(before ? 200 : 201, response, after.version);
    }));
  }

  private async assertScope(tx: Tx, businessId: string, body: PutPriceBody) {
    const [unit] = await tx
      .select({ id: productUnits.id })
      .from(productUnits)
      .where(and(eq(productUnits.id, body.productUnitId), eq(productUnits.businessId, businessId)));
    if (!unit) throw unprocessable('unit_not_found', 'That product unit does not exist.');
    const [level] = await tx
      .select({ id: priceLevels.id })
      .from(priceLevels)
      .where(and(eq(priceLevels.id, body.priceLevelId), eq(priceLevels.businessId, businessId)));
    if (!level) throw unprocessable('price_level_not_found', 'That price level does not exist.');
    if (body.locationId) {
      const [location] = await tx
        .select({ id: locations.id })
        .from(locations)
        .where(and(eq(locations.id, body.locationId), eq(locations.businessId, businessId)));
      if (!location) throw unprocessable('location_not_found', 'That location does not exist.');
    }
  }
}
