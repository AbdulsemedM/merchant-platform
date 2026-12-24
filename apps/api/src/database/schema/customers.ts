/**
 * Customers and the money received from them (slice 6 spec §6). Tenant
 * tables: each has `business_id` and an RLS policy in its migration. What
 * changes a debt is in `customer-entries.ts`.
 */
import { sql } from 'drizzle-orm';
import { bigint, boolean, check, foreignKey, index, integer, pgTable, text, unique, uuid } from 'drizzle-orm/pg-core';
import { createdAt, tstz } from './columns.js';
import { devices, users } from './identity.js';
import { businesses, locations } from './tenancy.js';

/** Master data with a version (ADR 0001). A customer belongs to the business, not to a location (§4.1). */
export const customers = pgTable(
  'customers',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    name: text('name').notNull(),
    /** International form when it reads as an Ethiopian number, else as typed. */
    phone: text('phone'),
    note: text('note'),
    /** The most they may owe; null for no limit, 0 for no credit. Checked on the phone (§4.3). */
    creditLimitSantim: bigint('credit_limit_santim', { mode: 'number' }),
    archivedAt: tstz('archived_at'),
    version: integer('version').notNull().default(1),
    createdBy: uuid('created_by')
      .notNull()
      .references(() => users.id),
    createdAt: createdAt(),
    updatedAt: tstz('updated_at').notNull().defaultNow(),
  },
  (t) => [
    unique('customers_business_id_key').on(t.businessId, t.id),
    check('customers_credit_limit', sql`${t.creditLimitSantim} is null or ${t.creditLimitSantim} >= 0`),
  ],
);

/** What a customer owes: the sum of their entries, kept by the server with each one. Below zero: paid ahead. */
export const customerBalances = pgTable(
  'customer_balances',
  {
    customerId: uuid('customer_id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    balanceSantim: bigint('balance_santim', { mode: 'number' }).notNull(),
    /** Raised by one with each entry. */
    version: integer('version').notNull(),
    /** When the latest payment that wasn't cancelled was made. */
    lastPaidAt: tstz('last_paid_at'),
    updatedAt: tstz('updated_at').notNull().defaultNow(),
  },
  (t) => [
    foreignKey({
      name: 'customer_balances_customer_fkey',
      columns: [t.businessId, t.customerId],
      foreignColumns: [customers.businessId, customers.id],
    }),
  ],
);

/** Money received towards a debt (§4.4). Append-only; how it was paid is in `payments`. */
export const customerPayments = pgTable(
  'customer_payments',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    customerId: uuid('customer_id').notNull(),
    locationId: uuid('location_id').notNull(),
    /** From the same counter as sales and returns (slice 5 spec §4.5). */
    number: text('number').notNull(),
    counter: bigint('counter', { mode: 'number' }).notNull(),
    numberRepeated: boolean('number_repeated').notNull().default(false),
    totalSantim: bigint('total_santim', { mode: 'number' }).notNull(),
    note: text('note'),
    actorUserId: uuid('actor_user_id')
      .notNull()
      .references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    occurredAt: tstz('occurred_at').notNull(),
    createdAt: createdAt(),
  },
  (t) => [
    unique('customer_payments_business_id_key').on(t.businessId, t.id),
    index('customer_payments_customer_idx').on(t.customerId, t.occurredAt),
    index('customer_payments_number_idx').on(t.businessId, t.number),
    index('customer_payments_counter_idx').on(t.businessId, t.deviceId, t.counter),
    foreignKey({
      name: 'customer_payments_customer_fkey',
      columns: [t.businessId, t.customerId],
      foreignColumns: [customers.businessId, customers.id],
    }),
    foreignKey({
      name: 'customer_payments_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    check('customer_payments_total', sql`${t.totalSantim} > 0`),
  ],
);

export type Customer = typeof customers.$inferSelect;
export type CustomerBalance = typeof customerBalances.$inferSelect;
export type CustomerPayment = typeof customerPayments.$inferSelect;
