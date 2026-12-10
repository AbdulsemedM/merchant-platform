import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, eq, sql } from 'drizzle-orm';
import { audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation, pgConstraint } from '../database/errors.js';
import { type Product, productCategories, type ProductUnit, products, productUnits } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { appendFeed, idempotent, type WriteRequest } from '../sync/write.js';
import type { CreateProductBody, UnitBody, UpdateProductBody } from './catalog.schemas.js';
import { answer, catalogFeed, checkBaseVersion, unprocessable } from './master-data.js';
import { assertUnitRules } from './units.js';

export const toProductResponse = (p: Product, units: readonly ProductUnit[]) => ({
  id: p.id,
  name: p.name,
  categoryId: p.categoryId,
  code: p.code,
  taxExempt: p.taxExempt,
  lowStockMilli: p.lowStockMilli,
  archived: p.archivedAt !== null,
  units: [...units]
    .sort((a, b) => Number(b.isBase) - Number(a.isBase) || a.sort - b.sort || a.factorMilli - b.factorMilli)
    .map((u) => ({
      id: u.id,
      key: u.unitKey as UnitBody['key'] & string,
      name: u.name,
      factorMilli: u.factorMilli,
      isBase: u.isBase,
      sort: u.sort,
      archived: u.archivedAt !== null,
    })),
  version: p.version,
});

export type ProductResponse = ReturnType<typeof toProductResponse>;

/**
 * Products with their units (slice 3 spec §4.2, §7). A product and its units
 * share one version and one feed row: a factor change is an edit to the product.
 */
@Injectable()
export class ProductsService {
  constructor(private readonly db: TenantDb) {}

  /** 201, or 200 with the product when its id already exists (a retry). */
  async create(business: BusinessRequest, body: CreateProductBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const existing = await this.load(tx, businessId, body.id);
        if (existing) return answer(200, toProductResponse(existing.product, existing.units), existing.product.version);

        assertUnitRules(body.units);
        await this.assertCategory(tx, businessId, body.categoryId);
        const [product] = await tx
          .insert(products)
          .values({ id: body.id, businessId, name: body.name, categoryId: body.categoryId ?? null, code: body.code ?? null, taxExempt: body.taxExempt, lowStockMilli: body.lowStockMilli ?? null })
          .returning();
        const units = await tx
          .insert(productUnits)
          .values(body.units.map((u) => unitRow(businessId, product.id, u)))
          .returning();
        const response = toProductResponse(product, units);
        await audit(tx, business.actor, 'product.create', 'product', product.id, null, response);
        await appendFeed(tx, business.actor, [catalogFeed('products', product.id, response, product.version)]);
        return answer(201, response, product.version);
      }));
    } catch (error) {
      throw mapConflict(error);
    }
  }

  async update(business: BusinessRequest, productId: string, body: UpdateProductBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const current = await this.load(tx, businessId, productId, true);
        if (!current) throw new AppError(HttpStatus.NOT_FOUND, 'product_not_found', 'Product not found.');
        const before = toProductResponse(current.product, current.units);
        checkBaseVersion(write.baseVersion, current.product.version, before);

        if (body.units) {
          assertUnitRules(body.units, current.units);
          const known = new Map(current.units.map((u) => [u.id, u]));
          for (const u of body.units) {
            const row = unitRow(businessId, productId, u);
            if (known.has(u.id)) {
              const { id: _id, businessId: _b, productId: _p, ...changes } = row;
              await tx
                .update(productUnits)
                .set({ ...changes, archivedAt: u.archived ? (known.get(u.id)!.archivedAt ?? new Date()) : null })
                .where(and(eq(productUnits.id, u.id), eq(productUnits.productId, productId)));
            } else {
              await tx.insert(productUnits).values(row);
            }
          }
        }
        if (body.categoryId) await this.assertCategory(tx, businessId, body.categoryId);

        const [product] = await tx
          .update(products)
          .set({
            name: body.name,
            categoryId: body.categoryId,
            code: body.code,
            taxExempt: body.taxExempt,
            lowStockMilli: body.lowStockMilli,
            archivedAt: body.archived === undefined ? undefined : body.archived ? (current.product.archivedAt ?? new Date()) : null,
            updatedAt: new Date(),
            version: sql`${products.version} + 1`,
          })
          .where(and(eq(products.id, productId), eq(products.businessId, businessId)))
          .returning();
        const units = await this.units(tx, businessId, productId);
        const after = toProductResponse(product, units);
        await audit(tx, business.actor, 'product.update', 'product', productId, before, after);
        await appendFeed(tx, business.actor, [catalogFeed('products', productId, after, product.version)]);
        return answer(200, after, product.version);
      }));
    } catch (error) {
      throw mapConflict(error);
    }
  }

  private async load(tx: Tx, businessId: string, productId: string, lock = false) {
    const query = tx
      .select()
      .from(products)
      .where(and(eq(products.id, productId), eq(products.businessId, businessId)));
    const [product] = lock ? await query.for('update') : await query;
    if (!product) return null;
    return { product, units: await this.units(tx, businessId, productId) };
  }

  private units(tx: Tx, businessId: string, productId: string) {
    return tx
      .select()
      .from(productUnits)
      .where(and(eq(productUnits.businessId, businessId), eq(productUnits.productId, productId)))
      .orderBy(asc(productUnits.sort));
  }

  private async assertCategory(tx: Tx, businessId: string, categoryId: string | null | undefined) {
    if (!categoryId) return;
    const [found] = await tx
      .select({ id: productCategories.id })
      .from(productCategories)
      .where(and(eq(productCategories.id, categoryId), eq(productCategories.businessId, businessId)));
    if (!found) throw unprocessable('category_not_found', 'That category does not exist.');
  }
}

function unitRow(businessId: string, productId: string, u: UnitBody) {
  return {
    id: u.id,
    businessId,
    productId,
    unitKey: u.key ?? null,
    name: u.key ? null : (u.name ?? null),
    factorMilli: u.factorMilli,
    isBase: u.isBase,
    sort: u.sort,
    archivedAt: u.archived ? new Date() : null,
  };
}

/** A taken code is a 422 (not 409: sync treats 409 as an edit conflict); an id clash with another business too. */
function mapConflict(error: unknown) {
  if (!isUniqueViolation(error)) return error;
  if (pgConstraint(error) === 'products_business_code_key') {
    return unprocessable('product_code_taken', 'Another product uses this code.');
  }
  return unprocessable('id_conflict', 'Use a new id.');
}
