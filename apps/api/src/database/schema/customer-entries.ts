/**
 * The customer ledger (slice 6 spec §4.2). Append-only: a debt is the sum of
 * its entries, corrected by further entries, never edited. Amounts are signed
 * santim: positive means the customer owes more.
 */
import { sql } from 'drizzle-orm';
import { bigint, check, foreignKey, index, integer, pgTable, text, uniqueIndex, uuid } from 'drizzle-orm/pg-core';
import { createdAt, tstz } from './columns.js';
import { customerPayments, customers } from './customers.js';
import { devices, users } from './identity.js';
import { saleReturns, sales } from './sales.js';
import { businesses, locations } from './tenancy.js';

export const CUSTOMER_ENTRY_KINDS = ['opening', 'sale', 'return', 'payment', 'payment_cancelled', 'correction'] as const;
export type CustomerEntryKind = (typeof CUSTOMER_ENTRY_KINDS)[number];

/** Why a debt was corrected. `wont_be_paid` only lowers it; `other` needs a note. */
export const CORRECTION_REASONS = ['wont_be_paid', 'mistake', 'other'] as const;
export type CorrectionReason = (typeof CORRECTION_REASONS)[number];

export const customerEntries = pgTable(
  'customer_entries',
  {
    /** The sale's, return's or payment's own id for those kinds, so a phone finds its entry by it. */
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    customerId: uuid('customer_id').notNull(),
    locationId: uuid('location_id').notNull(),
    kind: text('kind').$type<CustomerEntryKind>().notNull(),
    reason: text('reason').$type<CorrectionReason>(),
    amountSantim: bigint('amount_santim', { mode: 'number' }).notNull(),
    saleId: uuid('sale_id'),
    returnId: uuid('return_id'),
    /** The payment, also on the entry that cancels it. */
    paymentId: uuid('payment_id'),
    note: text('note'),
    /** The debt after this entry, and the balance version it produced. */
    balanceSantim: bigint('balance_santim', { mode: 'number' }).notNull(),
    balanceVersion: integer('balance_version').notNull(),
    actorUserId: uuid('actor_user_id')
      .notNull()
      .references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    occurredAt: tstz('occurred_at').notNull(),
    createdAt: createdAt(),
  },
  (t) => [
    uniqueIndex('customer_entries_version_key').on(t.customerId, t.balanceVersion),
    uniqueIndex('customer_entries_opening_key')
      .on(t.customerId)
      .where(sql`${t.kind} = 'opening'`),
    uniqueIndex('customer_entries_cancelled_key')
      .on(t.paymentId)
      .where(sql`${t.kind} = 'payment_cancelled'`),
    index('customer_entries_history_idx').on(t.customerId, t.occurredAt, t.balanceVersion),
    foreignKey({
      name: 'customer_entries_customer_fkey',
      columns: [t.businessId, t.customerId],
      foreignColumns: [customers.businessId, customers.id],
    }),
    foreignKey({
      name: 'customer_entries_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    foreignKey({ name: 'customer_entries_sale_fkey', columns: [t.businessId, t.saleId], foreignColumns: [sales.businessId, sales.id] }),
    foreignKey({
      name: 'customer_entries_return_fkey',
      columns: [t.businessId, t.returnId],
      foreignColumns: [saleReturns.businessId, saleReturns.id],
    }),
    foreignKey({
      name: 'customer_entries_payment_fkey',
      columns: [t.businessId, t.paymentId],
      foreignColumns: [customerPayments.businessId, customerPayments.id],
    }),
    check('customer_entries_kind', sql`${t.kind} in ('opening', 'sale', 'return', 'payment', 'payment_cancelled', 'correction')`),
    check(
      'customer_entries_sign',
      sql`case ${t.kind}
        when 'sale' then ${t.amountSantim} >= 0
        when 'return' then ${t.amountSantim} <= 0
        when 'payment' then ${t.amountSantim} < 0
        when 'correction' then ${t.amountSantim} <> 0
        else ${t.amountSantim} > 0 end`,
    ),
    check('customer_entries_sale', sql`(${t.kind} = 'sale') = (${t.saleId} is not null)`),
    check('customer_entries_return', sql`(${t.kind} = 'return') = (${t.returnId} is not null)`),
    check('customer_entries_payment', sql`(${t.kind} in ('payment', 'payment_cancelled')) = (${t.paymentId} is not null)`),
    check('customer_entries_reason', sql`(${t.kind} = 'correction') = (${t.reason} is not null)`),
  ],
);

export type CustomerEntry = typeof customerEntries.$inferSelect;
