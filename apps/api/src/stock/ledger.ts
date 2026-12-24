/**
 * The stock ledger's core (slice 4 spec §4), shared by everything that moves
 * stock: opening stock, adjustments, counts, sales and returns.
 */
import { HttpStatus } from '@nestjs/common';
import { sql } from 'drizzle-orm';
import { v5 } from 'uuid';
import { can, type MembershipAccess } from '../access/permissions.js';
import type { Actor } from '../business/audit.js';
import { AppError } from '../common/app-error.js';
import { type ProductUnit, type StockBalance, stockBalances, type StockMovement, stockMovements } from '../database/schema.js';
import type { Tx } from '../database/tenant-db.js';
import type { FeedEntry } from '../sync/write.js';

/** Feed entity name, as phones pull it (`/sync/stock-balances/changes`). */
export const STOCK_BALANCES = 'stock-balances';

/**
 * Namespaces of derived ids. Never change them: phones derive the same
 * balance ids, and count movements are keyed by theirs.
 */
const BALANCE_ID_NAMESPACE = '8b6f3d0e-2c47-4a1b-9e5d-7f2a6c9b1e30';
const COUNT_MOVEMENT_NAMESPACE = 'c41e9a27-5d3b-4f8e-a6c0-2b7d9e1f4a58';

/** A balance's id, from its location and product: the feed needs one per row. */
export const balanceId = (locationId: string, productId: string) => v5(`${locationId}/${productId}`, BALANCE_ID_NAMESPACE);

/** The movement a count line produced: the same on every retry of the count. */
export const countMovementId = (countId: string, productId: string) => v5(`${countId}/${productId}`, COUNT_MOVEMENT_NAMESPACE);

export const toBalanceResponse = (b: Pick<StockBalance, 'locationId' | 'productId' | 'quantityMilli' | 'version'>) => ({
  id: balanceId(b.locationId, b.productId),
  locationId: b.locationId,
  productId: b.productId,
  quantityMilli: b.quantityMilli,
  version: b.version,
});
export type BalanceResponse = ReturnType<typeof toBalanceResponse>;

/** A movement for someone with [access]: its cost only with `costs.view` at its location (§4.7). */
export const toMovementResponse = (m: StockMovement, access: MembershipAccess, actorName: string | null = null) => ({
  id: m.id,
  locationId: m.locationId,
  productId: m.productId,
  kind: m.kind,
  reason: m.reason,
  quantityMilli: m.quantityMilli,
  productUnitId: m.productUnitId,
  unitKey: m.unitKey,
  unitName: m.unitName,
  factorMilli: m.factorMilli,
  enteredMilli: m.enteredMilli,
  unitCostSantim: can(access, 'costs.view', m.locationId) ? m.unitCostSantim : null,
  note: m.note,
  countId: m.countId,
  balanceMilli: m.balanceMilli,
  balanceVersion: m.balanceVersion,
  actorUserId: m.actorUserId,
  actorName,
  deviceId: m.deviceId,
  occurredAt: m.occurredAt.toISOString(),
  createdAt: m.createdAt.toISOString(),
});
export type MovementResponse = ReturnType<typeof toMovementResponse>;

/**
 * Thousandths of the base unit for [enteredMilli] thousandths of a unit of
 * [factorMilli] (ADR 0002). Exact or refused: no rounding, ever.
 */
export function toBaseMilli(enteredMilli: number, factorMilli: number): number {
  const product = BigInt(enteredMilli) * BigInt(factorMilli);
  if (product % 1000n !== 0n) {
    throw unprocessable('quantity_precision', 'This quantity is finer than a thousandth of the base unit.');
  }
  const base = product / 1000n;
  if (base > BigInt(Number.MAX_SAFE_INTEGER)) throw unprocessable('quantity_too_large', 'This quantity is too large.');
  return Number(base);
}

export const unprocessable = (code: string, message: string, details?: Record<string, unknown>) =>
  new AppError(HttpStatus.UNPROCESSABLE_ENTITY, code, message, details);

/** One writer at a time per product and location: the opening check and the balance stay consistent. */
export async function lockBalance(tx: Tx, locationId: string, productId: string) {
  await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`stock:${locationId}:${productId}`}))`);
}

/** Adds [quantityMilli] to the balance, creating it at the first movement; raises its version by one. */
async function addToBalance(tx: Tx, businessId: string, locationId: string, productId: string, quantityMilli: number) {
  const [balance] = await tx
    .insert(stockBalances)
    .values({ businessId, locationId, productId, quantityMilli, version: 1 })
    .onConflictDoUpdate({
      target: [stockBalances.locationId, stockBalances.productId],
      set: {
        quantityMilli: sql`${stockBalances.quantityMilli} + ${quantityMilli}`,
        version: sql`${stockBalances.version} + 1`,
        updatedAt: new Date(),
      },
    })
    .returning();
  return balance;
}

/** The base unit is always 1000 thousandths; any other unit's factor is the phone's (ADR 0001 §8). */
export function assertFactor(unit: Pick<ProductUnit, 'isBase' | 'factorMilli' | 'productId'>, line: { factorMilli: number }) {
  if (unit.isBase && line.factorMilli !== unit.factorMilli) {
    throw unprocessable('unit_factor', 'The base unit’s factor is 1000.', { productId: unit.productId });
  }
}

/** The unit as the movement used it: its factor is the one sent, not today's. */
export const unitSnapshot = (unit: ProductUnit, factorMilli: number) => ({
  productUnitId: unit.id,
  unitKey: unit.unitKey,
  unitName: unit.name,
  factorMilli,
});

/** Balances go to the phones that may see their location (slice 2 spec §4.7). */
export const balanceFeed = (balance: StockBalance): FeedEntry => ({
  entity: STOCK_BALANCES,
  entityId: balanceId(balance.locationId, balance.productId),
  op: 'upsert',
  data: toBalanceResponse(balance),
  version: balance.version,
  locationId: balance.locationId,
});

type NewMovement = Omit<typeof stockMovements.$inferInsert, 'businessId' | 'balanceMilli' | 'balanceVersion' | 'actorUserId' | 'deviceId'>;

/**
 * Adds one movement and changes its balance with it. Callers that write
 * several do it in product order, so two of them never wait for each other
 * in a circle.
 */
export async function recordMovement(tx: Tx, actor: Actor, values: NewMovement): Promise<{ movement: StockMovement; balance: StockBalance }> {
  await lockBalance(tx, values.locationId, values.productId);
  const balance = await addToBalance(tx, actor.businessId, values.locationId, values.productId, values.quantityMilli);
  const [movement] = await tx
    .insert(stockMovements)
    .values({
      ...values,
      businessId: actor.businessId,
      balanceMilli: balance.quantityMilli,
      balanceVersion: balance.version,
      actorUserId: actor.userId,
      deviceId: actor.deviceId,
    })
    .returning();
  return { movement, balance };
}
