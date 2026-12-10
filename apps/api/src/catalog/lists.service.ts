import { HttpStatus, Injectable } from '@nestjs/common';
import { and, count, eq, isNull, ne, sql } from 'drizzle-orm';
import { v7 as uuid } from 'uuid';
import { type Actor, audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation } from '../database/errors.js';
import { type PriceLevel, priceLevels, type ProductCategory, productCategories } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { appendFeed, idempotent, type WriteRequest } from '../sync/write.js';
import {
  type CreateCategoryBody,
  type CreatePriceLevelBody,
  LEVEL_KEYS,
  MAX_ACTIVE_PRICE_LEVELS,
  type UpdateCategoryBody,
  type UpdatePriceLevelBody,
} from './catalog.schemas.js';
import { answer, catalogFeed, checkBaseVersion, unprocessable } from './master-data.js';

export const toCategoryResponse = (c: ProductCategory) => ({
  id: c.id,
  name: c.name,
  sort: c.sort,
  archived: c.archivedAt !== null,
  version: c.version,
});

export const toPriceLevelResponse = (l: PriceLevel) => ({
  id: l.id,
  key: l.levelKey as (typeof LEVEL_KEYS)[number] | null,
  name: l.name,
  sort: l.sort,
  archived: l.archivedAt !== null,
  version: l.version,
});

/**
 * Retail and Wholesale, which every business starts with (slice 3 spec §4.4).
 * Called in the transaction that creates the business.
 */
export async function seedPriceLevels(tx: Tx, actor: Actor) {
  const rows = await tx
    .insert(priceLevels)
    .values(LEVEL_KEYS.map((key, sort) => ({ id: uuid(), businessId: actor.businessId, levelKey: key, sort })))
    .returning();
  await appendFeed(tx, actor, rows.map((l) => catalogFeed('price-levels', l.id, toPriceLevelResponse(l), l.version)));
}

const notFound = (code: string, message: string) => new AppError(HttpStatus.NOT_FOUND, code, message);
const archivedAt = (archived: boolean | undefined, current: Date | null) =>
  archived === undefined ? undefined : archived ? (current ?? new Date()) : null;

/** Categories (`products.manage`) and price levels (owners), both business-wide master data. */
@Injectable()
export class ListsService {
  constructor(private readonly db: TenantDb) {}

  // ---- Categories ----

  async createCategory(business: BusinessRequest, body: CreateCategoryBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const [existing] = await tx
          .select()
          .from(productCategories)
          .where(and(eq(productCategories.id, body.id), eq(productCategories.businessId, businessId)));
        if (existing) return answer(200, toCategoryResponse(existing), existing.version);
        const [row] = await tx.insert(productCategories).values({ ...body, businessId }).returning();
        const response = toCategoryResponse(row);
        await audit(tx, business.actor, 'category.create', 'category', row.id, null, response);
        await appendFeed(tx, business.actor, [catalogFeed('categories', row.id, response, row.version)]);
        return answer(201, response, row.version);
      }));
    } catch (error) {
      throw isUniqueViolation(error) ? unprocessable('id_conflict', 'Use a new id.') : error;
    }
  }

  updateCategory(business: BusinessRequest, categoryId: string, body: UpdateCategoryBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
      const where = and(eq(productCategories.id, categoryId), eq(productCategories.businessId, businessId));
      const [before] = await tx.select().from(productCategories).where(where).for('update');
      if (!before) throw notFound('category_not_found', 'Category not found.');
      checkBaseVersion(write.baseVersion, before.version, toCategoryResponse(before));
      const [after] = await tx
        .update(productCategories)
        .set({
          name: body.name,
          sort: body.sort,
          archivedAt: archivedAt(body.archived, before.archivedAt),
          updatedAt: new Date(),
          version: sql`${productCategories.version} + 1`,
        })
        .where(where)
        .returning();
      const response = toCategoryResponse(after);
      await audit(tx, business.actor, 'category.update', 'category', after.id, toCategoryResponse(before), response);
      await appendFeed(tx, business.actor, [catalogFeed('categories', after.id, response, after.version)]);
      return answer(200, response, after.version);
    }));
  }

  // ---- Price levels ----

  async createPriceLevel(business: BusinessRequest, body: CreatePriceLevelBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const [existing] = await tx
          .select()
          .from(priceLevels)
          .where(and(eq(priceLevels.id, body.id), eq(priceLevels.businessId, businessId)));
        if (existing) return answer(200, toPriceLevelResponse(existing), existing.version);
        await this.lockLevels(tx, businessId);
        if ((await this.activeLevels(tx, businessId)) >= MAX_ACTIVE_PRICE_LEVELS) throw levelLimit();
        const [row] = await tx.insert(priceLevels).values({ ...body, businessId }).returning();
        const response = toPriceLevelResponse(row);
        await audit(tx, business.actor, 'price_level.create', 'price_level', row.id, null, response);
        await appendFeed(tx, business.actor, [catalogFeed('price-levels', row.id, response, row.version)]);
        return answer(201, response, row.version);
      }));
    } catch (error) {
      throw isUniqueViolation(error) ? unprocessable('id_conflict', 'Use a new id.') : error;
    }
  }

  updatePriceLevel(business: BusinessRequest, levelId: string, body: UpdatePriceLevelBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
      await this.lockLevels(tx, businessId);
      const where = and(eq(priceLevels.id, levelId), eq(priceLevels.businessId, businessId));
      const [before] = await tx.select().from(priceLevels).where(where).for('update');
      if (!before) throw notFound('price_level_not_found', 'Price level not found.');
      checkBaseVersion(write.baseVersion, before.version, toPriceLevelResponse(before));

      if (body.archived === true && before.archivedAt === null) {
        const [{ others }] = await tx
          .select({ others: count() })
          .from(priceLevels)
          .where(and(eq(priceLevels.businessId, businessId), isNull(priceLevels.archivedAt), ne(priceLevels.id, levelId)));
        if (others === 0) throw unprocessable('last_price_level', 'A business keeps at least one price level.');
      }
      if (body.archived === false && before.archivedAt !== null) {
        if ((await this.activeLevels(tx, businessId)) >= MAX_ACTIVE_PRICE_LEVELS) throw levelLimit();
      }

      const [after] = await tx
        .update(priceLevels)
        .set({
          // A new name replaces the built-in one, which is shown in each person's language.
          ...(body.name === undefined ? {} : { name: body.name, levelKey: null }),
          sort: body.sort,
          archivedAt: archivedAt(body.archived, before.archivedAt),
          updatedAt: new Date(),
          version: sql`${priceLevels.version} + 1`,
        })
        .where(where)
        .returning();
      const response = toPriceLevelResponse(after);
      await audit(tx, business.actor, 'price_level.update', 'price_level', after.id, toPriceLevelResponse(before), response);
      await appendFeed(tx, business.actor, [catalogFeed('price-levels', after.id, response, after.version)]);
      return answer(200, response, after.version);
    }));
  }

  /** Serializes level changes per business, so two can't pass the count checks together. */
  private async lockLevels(tx: Tx, businessId: string) {
    await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`price-levels:${businessId}`}))`);
  }

  private async activeLevels(tx: Tx, businessId: string) {
    const [{ n }] = await tx
      .select({ n: count() })
      .from(priceLevels)
      .where(and(eq(priceLevels.businessId, businessId), isNull(priceLevels.archivedAt)));
    return n;
  }
}

function levelLimit() {
  return unprocessable('price_level_limit', `A business can have at most ${MAX_ACTIVE_PRICE_LEVELS} active price levels.`, {
    max: MAX_ACTIVE_PRICE_LEVELS,
  });
}
