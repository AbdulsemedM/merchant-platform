import { HttpStatus, Injectable } from '@nestjs/common';
import { and, desc, eq, inArray, lt } from 'drizzle-orm';
import { can } from '../access/permissions.js';
import { audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import {
  locations,
  productUnits,
  products,
  stockBalances,
  stockCountLines,
  stockCounts,
  stockMovements,
  users,
} from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { appendFeed, command, type FeedEntry, idempotent, type WriteRequest, type WriteResult } from '../sync/write.js';
import {
  assertFactor,
  balanceFeed,
  type BalanceResponse,
  countMovementId,
  lockBalance,
  type MovementResponse,
  recordMovement,
  toBalanceResponse,
  toBaseMilli,
  toMovementResponse,
  unitSnapshot,
  unprocessable,
} from './ledger.js';
import type { CreateCountBody, CreateMovementBody, HistoryQuery } from './stock.schemas.js';

/**
 * The stock ledger (slice 4 spec §4). Every write is a command (ADR 0001):
 * applied once, or quarantined when its actor lost the permission while the
 * phone was offline. A movement and the balance it changes commit together.
 */
@Injectable()
export class StockService {
  constructor(private readonly db: TenantDb) {}

  /** Opening stock or an adjustment: 201, 200 for a movement already recorded, or 202 quarantined. */
  move(business: BusinessRequest, body: CreateMovementBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () =>
        command(
          tx,
          business,
          {
            entity: 'stock-movements',
            entityId: body.id,
            permission: 'stock.adjust',
            locationId: body.locationId,
            body,
            occurredAt: body.occurredAt,
          },
          async (): Promise<WriteResult> => {
            const existing = await this.movement(tx, businessId, body.id);
            if (existing) {
              return {
                status: 200,
                body: { movement: toMovementResponse(existing, business.access), balance: await this.balance(tx, existing) },
              };
            }
            await this.assertLocation(tx, businessId, body.locationId);
            const product = await this.product(tx, businessId, body.productId);
            if (body.kind === 'opening' && product.archivedAt) {
              throw unprocessable('product_archived', 'An archived product gets no opening stock.');
            }
            const unit = await this.unit(tx, businessId, body.productId, body.productUnitId);
            assertFactor(unit, body);
            const base = toBaseMilli(body.enteredMilli, body.factorMilli);
            const quantityMilli = body.direction === 'out' ? -base : base;

            await lockBalance(tx, body.locationId, body.productId);
            if (body.kind === 'opening') {
              const [opening] = await tx
                .select({ id: stockMovements.id })
                .from(stockMovements)
                .where(
                  and(
                    eq(stockMovements.locationId, body.locationId),
                    eq(stockMovements.productId, body.productId),
                    eq(stockMovements.kind, 'opening'),
                  ),
                );
              if (opening) {
                throw new AppError(
                  HttpStatus.CONFLICT,
                  'opening_exists',
                  'This product already has opening stock here. Use an adjustment.',
                  { movementId: opening.id },
                );
              }
            }
            const { movement, balance } = await recordMovement(tx, business.actor, {
              id: body.id,
              locationId: body.locationId,
              productId: body.productId,
              kind: body.kind,
              reason: body.kind === 'adjustment' ? body.reason : null,
              quantityMilli,
              ...unitSnapshot(unit, body.factorMilli),
              enteredMilli: body.enteredMilli,
              unitCostSantim: body.kind === 'opening' ? (body.unitCostSantim ?? null) : null,
              note: body.note ?? null,
              occurredAt: body.occurredAt,
            });
            // The audit log keeps the whole movement, cost included.
            await audit(tx, business.actor, `stock.${body.kind}`, 'stock_movement', movement.id, null, movement);
            await appendFeed(tx, business.actor, [balanceFeed(balance)]);
            return { status: 201, body: { movement: toMovementResponse(movement, business.access), balance: toBalanceResponse(balance) } };
          },
        ),
      ),
    );
  }

  /**
   * A finished count: one movement per product whose count differs from what
   * the phone expected (§4.5). 201, 200 for a count already recorded, or 202.
   */
  count(business: BusinessRequest, body: CreateCountBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () =>
        command(
          tx,
          business,
          {
            entity: 'stock-counts',
            entityId: body.id,
            permission: 'stock.count',
            locationId: body.locationId,
            body,
            occurredAt: body.finishedAt,
          },
          async (): Promise<WriteResult> => {
            const [existing] = await tx
              .select()
              .from(stockCounts)
              .where(and(eq(stockCounts.businessId, businessId), eq(stockCounts.id, body.id)));
            if (existing) return { status: 200, body: await this.countAnswer(tx, business, existing.id) };

            await this.assertLocation(tx, businessId, body.locationId);
            const productIds = body.lines.map((l) => l.productId);
            if (new Set(productIds).size !== productIds.length) {
              throw unprocessable('duplicate_product', 'A product is counted once per count.');
            }
            const known = new Set(
              (
                await tx
                  .select({ id: products.id })
                  .from(products)
                  .where(and(eq(products.businessId, businessId), inArray(products.id, productIds)))
              ).map((p) => p.id),
            );
            const missing = productIds.find((id) => !known.has(id));
            if (missing) throw unprocessable('product_not_found', 'A counted product was not found.', { productId: missing });
            const units = new Map(
              (
                await tx
                  .select()
                  .from(productUnits)
                  .where(
                    and(
                      eq(productUnits.businessId, businessId),
                      inArray(
                        productUnits.id,
                        body.lines.map((l) => l.productUnitId),
                      ),
                    ),
                  )
              ).map((u) => [u.id, u]),
            );
            for (const line of body.lines) {
              const unit = units.get(line.productUnitId);
              if (!unit || unit.productId !== line.productId) {
                throw unprocessable('unit_not_found', 'A unit is not one of its product’s units.', { productId: line.productId });
              }
              assertFactor(unit, line);
            }

            await tx
              .insert(stockCounts)
              .values({
                id: body.id,
                businessId,
                locationId: body.locationId,
                scope: body.scope,
                categoryId: body.categoryId ?? null,
                note: body.note ?? null,
                actorUserId: business.actor.userId,
                deviceId: business.actor.deviceId,
                startedAt: body.startedAt,
                finishedAt: body.finishedAt,
              });

            const feed: FeedEntry[] = [];
            const balances: BalanceResponse[] = [];
            const movements: MovementResponse[] = [];
            // In product order, so two counts at the same location never wait for each other in a circle.
            for (const line of [...body.lines].sort((a, b) => (a.productId < b.productId ? -1 : 1))) {
              const unit = units.get(line.productUnitId)!;
              const countedMilli = toBaseMilli(line.enteredMilli, line.factorMilli);
              await tx
                .insert(stockCountLines)
                .values({
                  countId: body.id,
                  businessId,
                  productId: line.productId,
                  countedMilli,
                  expectedMilli: line.expectedMilli,
                  productUnitId: line.productUnitId,
                  enteredMilli: line.enteredMilli,
                });
              const difference = countedMilli - line.expectedMilli;
              if (difference === 0) continue;

              const { movement, balance } = await recordMovement(tx, business.actor, {
                id: countMovementId(body.id, line.productId),
                locationId: body.locationId,
                productId: line.productId,
                kind: 'count',
                quantityMilli: difference,
                ...unitSnapshot(unit, line.factorMilli),
                enteredMilli: line.enteredMilli,
                countId: body.id,
                occurredAt: body.finishedAt,
              });
              movements.push(toMovementResponse(movement, business.access));
              balances.push(toBalanceResponse(balance));
              feed.push(balanceFeed(balance));
            }
            await audit(tx, business.actor, 'stock.count', 'stock_count', body.id, null, {
              locationId: body.locationId,
              scope: body.scope,
              lines: body.lines.length,
              differences: movements.length,
            });
            await appendFeed(tx, business.actor, feed);
            return { status: 201, body: { id: body.id, movements, balances } };
          },
        ),
      ),
    );
  }

  /** A product's movements at a location, newest first (§3.5). Needs `stock.view` there. */
  history(business: BusinessRequest, query: HistoryQuery) {
    if (!can(business.access, 'stock.view', query.locationId)) {
      throw new AppError(HttpStatus.FORBIDDEN, 'permission_denied', 'You do not have permission to do this.', {
        permission: 'stock.view',
        locationId: query.locationId,
      });
    }
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const where = [
        eq(stockMovements.businessId, businessId),
        eq(stockMovements.locationId, query.locationId),
        eq(stockMovements.productId, query.productId),
      ];
      if (query.before) {
        const [cursor] = await tx
          .select({ balanceVersion: stockMovements.balanceVersion })
          .from(stockMovements)
          .where(and(...where, eq(stockMovements.id, query.before)));
        if (cursor) where.push(lt(stockMovements.balanceVersion, cursor.balanceVersion));
      }
      const rows = await tx
        .select({ movement: stockMovements, actorName: users.name })
        .from(stockMovements)
        .leftJoin(users, eq(users.id, stockMovements.actorUserId))
        .where(and(...where))
        .orderBy(desc(stockMovements.balanceVersion))
        .limit(query.limit + 1);
      const page = rows.slice(0, query.limit);
      return {
        movements: page.map((r) => toMovementResponse(r.movement, business.access, r.actorName)),
        next: rows.length > query.limit ? page[page.length - 1].movement.id : null,
      };
    });
  }

  private async countAnswer(tx: Tx, business: BusinessRequest, countId: string) {
    const rows = await tx
      .select()
      .from(stockMovements)
      .where(and(eq(stockMovements.businessId, business.ctx.businessId), eq(stockMovements.countId, countId)));
    const balances = await Promise.all(rows.map((m) => this.balance(tx, m)));
    return { id: countId, movements: rows.map((m) => toMovementResponse(m, business.access)), balances };
  }

  private async movement(tx: Tx, businessId: string, id: string) {
    const [row] = await tx
      .select()
      .from(stockMovements)
      .where(and(eq(stockMovements.businessId, businessId), eq(stockMovements.id, id)));
    return row;
  }

  /** The balance as it is now: a retry answers the current state. */
  private async balance(tx: Tx, m: { locationId: string; productId: string }): Promise<BalanceResponse> {
    const [row] = await tx
      .select()
      .from(stockBalances)
      .where(and(eq(stockBalances.locationId, m.locationId), eq(stockBalances.productId, m.productId)));
    return toBalanceResponse(row);
  }

  private async assertLocation(tx: Tx, businessId: string, locationId: string) {
    const [row] = await tx
      .select({ id: locations.id })
      .from(locations)
      .where(and(eq(locations.businessId, businessId), eq(locations.id, locationId)));
    if (!row) throw unprocessable('location_not_found', 'Location not found.');
  }

  private async product(tx: Tx, businessId: string, productId: string) {
    const [row] = await tx
      .select()
      .from(products)
      .where(and(eq(products.businessId, businessId), eq(products.id, productId)));
    if (!row) throw unprocessable('product_not_found', 'Product not found.');
    return row;
  }

  /** One of the product's units; an archived one too, which a phone may have used before it was archived. */
  private async unit(tx: Tx, businessId: string, productId: string, unitId: string) {
    const [row] = await tx
      .select()
      .from(productUnits)
      .where(and(eq(productUnits.businessId, businessId), eq(productUnits.id, unitId), eq(productUnits.productId, productId)));
    if (!row) throw unprocessable('unit_not_found', 'This unit is not one of the product’s units.');
    return row;
  }
}
