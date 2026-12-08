/**
 * Drizzle schema. Tables are added slice by slice (identity & tenancy first).
 *
 * Rules for every table (ADR 0002, ADR 0003):
 * - Tenant tables carry `business_id` and get a row-level security policy in
 *   the same migration.
 * - Money columns are `bigint` santim; quantities are `bigint` thousandths of
 *   the base unit. No `real`/`double precision`/`numeric` for either.
 * - Primary keys are client-generated UUIDv7 (`uuid`), not serials.
 */
export {};
