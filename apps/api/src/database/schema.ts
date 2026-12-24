/**
 * Drizzle schema. Tables are added slice by slice.
 *
 * Rules for every table (ADR 0002, ADR 0003):
 * - Tenant tables carry `business_id` and get a row-level security policy,
 *   `FORCE ROW LEVEL SECURITY` and `app_user` grants in the same migration.
 * - Money columns are `bigint` santim; quantities are `bigint` thousandths of
 *   the base unit. No `real`/`double precision`/`numeric` for either.
 * - Primary keys are UUIDv7 (`uuid`), not serials: client-generated for
 *   records the app creates, server-generated otherwise.
 * - Timestamps are `timestamptz`.
 */
export * from './schema/identity.js';
export * from './schema/tenancy.js';
export * from './schema/sync.js';
export * from './schema/catalog.js';
export * from './schema/stock.js';
export * from './schema/sales.js';
export * from './schema/customers.js';
export * from './schema/customer-entries.js';
