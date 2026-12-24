/**
 * What sales, returns and money received from customers share: how money was
 * paid, and the numbers people read (slice 5 spec §4.5, slice 6 §4.4).
 */
import { and, eq, sql } from 'drizzle-orm';
import { z } from 'zod';
import type { Actor } from '../business/audit.js';
import { customerPayments, type Payment, PAYMENT_METHODS, payments, saleReturns, sales } from '../database/schema.js';
import type { Tx } from '../database/tenant-db.js';

/** Santim: low enough that no sum of a sale's lines leaves what JSON carries exactly (ADR 0002). */
export const santim = z.number().int().min(0).max(10_000_000_000_000);
export const text = (max: number) => z.string().trim().min(1).max(max);
/** The phone's time when it was made (slice 2 spec §4.13). */
export const occurredAt = z.iso.datetime({ offset: true }).transform((s) => new Date(s));

/** `<location code>-<device code>-<counter>` (slice 5 spec §4.5). */
export const number = z.string().regex(/^[A-Z0-9]{2,4}-D\d{2,6}-\d{6,12}$/, 'Not a sale number');

export const noRepeats = (ids: string[]) => new Set(ids).size === ids.length;

export const paymentSchema = z
  .strictObject({
    id: z.uuid(),
    method: z.enum(PAYMENT_METHODS),
    amountSantim: santim.min(1),
    /** Cash only: what the customer gave. */
    tenderedSantim: santim.nullable().optional(),
    reference: text(100).nullable().optional(),
  })
  .refine((p) => p.tenderedSantim == null || (p.method === 'cash' && p.tenderedSantim >= p.amountSantim), {
    path: ['tenderedSantim'],
    message: 'Only cash is given, and at least its amount.',
  });
export type PaymentBody = z.infer<typeof paymentSchema>;

export const paymentResponse = z.object({
  id: z.uuid(),
  method: z.enum(PAYMENT_METHODS),
  /** Negative when given back. */
  amountSantim: z.number().int(),
  tenderedSantim: z.number().int().nullable(),
  reference: z.string().nullable(),
});

export const toPaymentResponse = (p: Payment) => ({
  id: p.id,
  method: p.method,
  amountSantim: p.amountSantim,
  tenderedSantim: p.tenderedSantim,
  reference: p.reference,
});

export const paid = (list: readonly PaymentBody[]) => list.reduce((a, p) => a + p.amountSantim, 0);

/** Records how money came in (1) or was given back (-1), for one sale, return or customer payment. */
export async function pay(
  tx: Tx,
  actor: Actor,
  list: readonly PaymentBody[],
  of: { saleId?: string; returnId?: string; customerPaymentId?: string; locationId: string; occurredAt: Date },
  direction: 1 | -1,
) {
  if (list.length === 0) return;
  await tx.insert(payments).values(
    list.map((p) => ({
      id: p.id,
      businessId: actor.businessId,
      ...of,
      method: p.method,
      amountSantim: direction * p.amountSantim,
      tenderedSantim: direction === 1 ? (p.tenderedSantim ?? null) : null,
      reference: p.reference ?? null,
      actorUserId: actor.userId,
      deviceId: actor.deviceId,
    })),
  );
}

/** A number's counter, and whether another sale, return or payment has it: recorded all the same. */
export async function takeNumber(tx: Tx, businessId: string, value: string) {
  await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`number:${businessId}:${value}`}))`);
  let repeated = false;
  for (const table of [sales, saleReturns, customerPayments] as const) {
    const [used] = await tx
      .select({ id: table.id })
      .from(table)
      .where(and(eq(table.businessId, businessId), eq(table.number, value)))
      .limit(1);
    repeated ||= used !== undefined;
  }
  return { counter: Number(value.slice(value.lastIndexOf('-') + 1)), repeated };
}
