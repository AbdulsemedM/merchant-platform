import { z } from 'zod';
import { CORRECTION_REASONS, CUSTOMER_ENTRY_KINDS } from '../database/schema.js';
import { noRepeats, number, occurredAt, paymentResponse, paymentSchema, santim, text } from '../sales/payments.js';

/** Adding one is never refused for a permission, so nothing here may need one (slice 6 spec §4.1): no credit limit. */
export const createCustomerSchema = z.strictObject({
  id: z.uuid(),
  name: text(120),
  phone: text(30).nullable().optional(),
  note: text(500).nullable().optional(),
});
export type CreateCustomerBody = z.infer<typeof createCustomerSchema>;

/** Only what changed, so that two people's changes to different details are both kept (§3.7). */
export const updateCustomerSchema = z.strictObject({
  name: text(120).optional(),
  phone: text(30).nullable().optional(),
  note: text(500).nullable().optional(),
  /** Null for no limit, 0 for no credit. */
  creditLimitSantim: santim.nullable().optional(),
  archived: z.boolean().optional(),
});
export type UpdateCustomerBody = z.infer<typeof updateCustomerSchema>;

export const customerResponse = z.object({
  id: z.uuid(),
  name: z.string(),
  phone: z.string().nullable(),
  note: z.string().nullable(),
  creditLimitSantim: z.number().int().nullable(),
  archived: z.boolean(),
  version: z.number().int(),
});

/** Money received towards a debt (§4.4). */
export const createCustomerPaymentSchema = z
  .strictObject({
    id: z.uuid(),
    customerId: z.uuid(),
    locationId: z.uuid(),
    number,
    totalSantim: santim.min(1),
    payments: z.array(paymentSchema).min(1).max(10),
    note: text(500).nullable().optional(),
    occurredAt,
  })
  .refine((b) => noRepeats(b.payments.map((p) => p.id)), { path: ['payments'], message: 'A payment id is used twice.' });
export type CreateCustomerPaymentBody = z.infer<typeof createCustomerPaymentSchema>;

export const cancelPaymentSchema = z.strictObject({ reason: text(500) });
export type CancelPaymentBody = z.infer<typeof cancelPaymentSchema>;

const signed = z.number().int().min(-10_000_000_000_000).max(10_000_000_000_000);
const entryBase = { id: z.uuid(), customerId: z.uuid(), locationId: z.uuid(), note: text(500).nullable().optional(), occurredAt };

/** What they owed before Vexon, or a correction (§3.5). */
export const createCustomerEntrySchema = z
  .discriminatedUnion('kind', [
    z.strictObject({ ...entryBase, kind: z.literal('opening'), amountSantim: santim.min(1) }),
    z.strictObject({ ...entryBase, kind: z.literal('correction'), reason: z.enum(CORRECTION_REASONS), amountSantim: signed }),
  ])
  .refine((e) => e.amountSantim !== 0, { path: ['amountSantim'], message: 'A correction changes the debt.' })
  .refine((e) => e.kind !== 'correction' || e.reason !== 'wont_be_paid' || e.amountSantim < 0, {
    path: ['amountSantim'],
    message: 'A debt that won’t be paid is taken off.',
  })
  .refine((e) => e.kind !== 'correction' || e.reason !== 'other' || e.note, { path: ['note'], message: 'Say why.' });
export type CreateCustomerEntryBody = z.infer<typeof createCustomerEntrySchema>;

export const listEntriesQuerySchema = z.strictObject({
  /** Made at or after, and before. */
  from: occurredAt.optional(),
  to: occurredAt.optional(),
  /** An entry id: older ones only. */
  before: z.uuid().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});
export type ListEntriesQuery = z.infer<typeof listEntriesQuerySchema>;

export const customerBalanceResponse = z.object({
  /** The customer's id. */
  id: z.uuid(),
  /** Below zero when they paid ahead. */
  balanceSantim: z.number().int(),
  version: z.number().int(),
  lastPaidAt: z.iso.datetime().nullable(),
});

const entryResponse = z.object({
  id: z.uuid(),
  customerId: z.uuid(),
  locationId: z.uuid(),
  kind: z.enum(CUSTOMER_ENTRY_KINDS),
  reason: z.enum(CORRECTION_REASONS).nullable(),
  /** Positive when they owe more. */
  amountSantim: z.number().int(),
  saleId: z.uuid().nullable(),
  returnId: z.uuid().nullable(),
  /** The payment, also on the entry that cancels it. */
  paymentId: z.uuid().nullable(),
  note: z.string().nullable(),
  /** The balance version it produced: phones use it not to count it twice. */
  balanceVersion: z.number().int(),
  occurredAt: z.iso.datetime(),
  createdAt: z.iso.datetime(),
});

/** An entry and the balance now, for the phone that made it. */
export const customerChange = z.object({ entry: entryResponse, balance: customerBalanceResponse });

export const customerPaymentResponse = z.object({
  id: z.uuid(),
  customerId: z.uuid(),
  locationId: z.uuid(),
  number: z.string(),
  numberRepeated: z.boolean(),
  totalSantim: z.number().int(),
  note: z.string().nullable(),
  payments: z.array(paymentResponse),
  occurredAt: z.iso.datetime(),
  createdAt: z.iso.datetime(),
});
export const createCustomerPaymentResponse = z.object({ payment: customerPaymentResponse, customer: customerChange });
export const createCustomerEntryResponse = z.object({ customer: customerChange });

export const listEntriesResponse = z.object({
  /** Newest first, by when they were made. */
  entries: z.array(
    entryResponse.extend({
      /** What they owed after it, in that order. */
      balanceSantim: z.number().int(),
      /** The sale's, return's or payment's; null for the others. */
      number: z.string().nullable(),
      /** The whole sale, return or payment, of which `amountSantim` is the part that changed the debt. */
      totalSantim: z.number().int().nullable(),
      actorName: z.string().nullable(),
      /** A payment that was cancelled later. */
      cancelled: z.boolean(),
      /** How a payment was made, or given back when cancelled; empty for the others. */
      payments: z.array(paymentResponse),
    }),
  ),
  /** What they owed just before `from`; 0 without it. */
  startSantim: z.number().int(),
  /** Pass as `before` for the next page; null at the oldest. */
  next: z.uuid().nullable(),
});
