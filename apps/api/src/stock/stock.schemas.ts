import { z } from 'zod';
import { ADJUSTMENT_REASONS, ADJUSTMENT_REASONS_IN, ADJUSTMENT_REASONS_OUT, STOCK_MOVEMENT_KINDS } from '../database/schema.js';

/** Thousandths (ADR 0002): whole numbers within what JSON carries exactly. */
const milli = z.number().int().min(1).max(1_000_000_000_000);
/** The unit's factor when the phone used it (ADR 0001 §8): the factor may have changed before this arrives. */
const factorMilli = z.number().int().min(1).max(1_000_000_000);
const note = z.string().trim().min(1).max(500);
/** The phone's time when it was made (slice 2 spec §4.13). */
const occurredAt = z.iso.datetime({ offset: true }).transform((s) => new Date(s));

/** One opening-stock or adjustment movement (slice 4 spec §3.1, §3.2). */
export const createMovementSchema = z
  .strictObject({
    id: z.uuid(),
    locationId: z.uuid(),
    productId: z.uuid(),
    kind: z.enum(['opening', 'adjustment']),
    /** Adjustments only: stock in or out. */
    direction: z.enum(['in', 'out']).optional(),
    reason: z.enum(ADJUSTMENT_REASONS).optional(),
    /** The unit the quantity was typed in, and the quantity in it. */
    productUnitId: z.uuid(),
    factorMilli,
    enteredMilli: milli,
    /** Opening stock only: santim per unit typed. */
    unitCostSantim: z.number().int().min(0).max(Number.MAX_SAFE_INTEGER).nullable().optional(),
    note: note.nullable().optional(),
    occurredAt,
  })
  .superRefine((b, ctx) => {
    if (b.kind === 'opening') {
      if (b.direction !== undefined || b.reason !== undefined)
        ctx.addIssue({ code: 'custom', message: 'Opening stock has no direction or reason.' });
    } else {
      if (b.direction === undefined || b.reason === undefined)
        ctx.addIssue({ code: 'custom', message: 'An adjustment needs a direction and a reason.' });
      if (b.unitCostSantim != null) ctx.addIssue({ code: 'custom', message: 'Only opening stock carries a cost.' });
      const allowed: readonly string[] = b.direction === 'in' ? ADJUSTMENT_REASONS_IN : ADJUSTMENT_REASONS_OUT;
      if (b.reason !== undefined && !allowed.includes(b.reason)) {
        ctx.addIssue({ code: 'custom', path: ['reason'], message: `Not a reason for stock ${b.direction}.` });
      }
      if (b.reason === 'other' && !b.note) ctx.addIssue({ code: 'custom', path: ['note'], message: 'Other needs a note.' });
    }
  });
export type CreateMovementBody = z.infer<typeof createMovementSchema>;

/** A finished count (slice 4 spec §3.3). */
export const createCountSchema = z.strictObject({
  id: z.uuid(),
  locationId: z.uuid(),
  scope: z.enum(['all', 'category', 'picked']),
  categoryId: z.uuid().nullable().optional(),
  note: note.nullable().optional(),
  startedAt: occurredAt,
  finishedAt: occurredAt,
  lines: z
    .array(
      z.strictObject({
        productId: z.uuid(),
        productUnitId: z.uuid(),
        factorMilli,
        /** What was counted, in that unit. Zero is a count too. */
        enteredMilli: z.number().int().min(0).max(1_000_000_000_000),
        /** What the phone showed when the count was typed, in thousandths of the base unit (§4.5). */
        expectedMilli: z.number().int().min(-1_000_000_000_000).max(1_000_000_000_000),
      }),
    )
    .min(1)
    .max(5000),
});
export type CreateCountBody = z.infer<typeof createCountSchema>;

export const historyQuerySchema = z.strictObject({
  locationId: z.uuid(),
  productId: z.uuid(),
  /** A movement id: older ones only. */
  before: z.uuid().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});
export type HistoryQuery = z.infer<typeof historyQuerySchema>;

export const balanceResponse = z.object({
  id: z.uuid(),
  locationId: z.uuid(),
  productId: z.uuid(),
  quantityMilli: z.number().int(),
  version: z.number().int(),
});

export const movementResponse = z.object({
  id: z.uuid(),
  locationId: z.uuid(),
  productId: z.uuid(),
  kind: z.enum(STOCK_MOVEMENT_KINDS),
  reason: z.enum(ADJUSTMENT_REASONS).nullable(),
  quantityMilli: z.number().int(),
  productUnitId: z.uuid(),
  unitKey: z.string().nullable(),
  unitName: z.string().nullable(),
  factorMilli: z.number().int(),
  enteredMilli: z.number().int(),
  /** Null too for people without `costs.view` (§4.7). */
  unitCostSantim: z.number().int().nullable(),
  note: z.string().nullable(),
  countId: z.uuid().nullable(),
  /** The balance after this movement. */
  balanceMilli: z.number().int(),
  balanceVersion: z.number().int(),
  actorUserId: z.uuid(),
  actorName: z.string().nullable(),
  deviceId: z.uuid().nullable(),
  occurredAt: z.iso.datetime(),
  createdAt: z.iso.datetime(),
});

/** The movement and the balance it produced (§8: the phone keeps `balance.version`). */
export const createMovementResponse = z.object({ movement: movementResponse, balance: balanceResponse });

export const createCountResponse = z.object({
  id: z.uuid(),
  /** One per product whose count differed. */
  movements: z.array(movementResponse),
  balances: z.array(balanceResponse),
});

export const historyResponse = z.object({
  movements: z.array(movementResponse),
  /** Pass as `before` for the next page; null at the oldest. */
  next: z.uuid().nullable(),
});
