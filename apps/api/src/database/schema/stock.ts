/**
 * The stock ledger (slice 4 spec §6). Tenant tables: each has `business_id`
 * and an RLS policy in its migration. Movements are append-only commands
 * (ADR 0001): never updated or deleted, corrected by further movements.
 * Quantities are signed thousandths of the product's base unit (ADR 0002).
 */
import { sql } from 'drizzle-orm';
import { bigint, check, foreignKey, integer, pgTable, primaryKey, text, unique, uniqueIndex, uuid } from 'drizzle-orm/pg-core';
import { products, productUnits } from './catalog.js';
import { createdAt, tstz } from './columns.js';
import { saleLines, saleReturnLines } from './sales.js';
import { devices, users } from './identity.js';
import { businesses, locations } from './tenancy.js';

export const STOCK_MOVEMENT_KINDS = ['opening', 'adjustment', 'count', 'sale', 'return'] as const;
export type StockMovementKind = (typeof STOCK_MOVEMENT_KINDS)[number];

/** Why stock went out or came in (slice 4 spec §3.2). `other` needs a note. */
export const ADJUSTMENT_REASONS_OUT = ['damaged', 'expired', 'lost', 'own_use', 'correction', 'other'] as const;
export const ADJUSTMENT_REASONS_IN = ['found', 'correction', 'other'] as const;
export const ADJUSTMENT_REASONS = ['damaged', 'expired', 'lost', 'own_use', 'found', 'correction', 'other'] as const;
export type AdjustmentReason = (typeof ADJUSTMENT_REASONS)[number];

export const stockCounts = pgTable(
  'stock_counts',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    locationId: uuid('location_id').notNull(),
    /** What was counted: every product, one category, or products picked one by one. */
    scope: text('scope').notNull(),
    categoryId: uuid('category_id'),
    note: text('note'),
    actorUserId: uuid('actor_user_id')
      .notNull()
      .references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    startedAt: tstz('started_at').notNull(),
    finishedAt: tstz('finished_at').notNull(),
    createdAt: createdAt(),
  },
  (t) => [
    unique('stock_counts_business_id_key').on(t.businessId, t.id),
    foreignKey({
      name: 'stock_counts_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    check('stock_counts_scope', sql`${t.scope} in ('all', 'category', 'picked')`),
  ],
);

export const stockCountLines = pgTable(
  'stock_count_lines',
  {
    countId: uuid('count_id').notNull(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    productId: uuid('product_id').notNull(),
    countedMilli: bigint('counted_milli', { mode: 'number' }).notNull(),
    /** What the phone showed when the count was typed (spec §4.5). */
    expectedMilli: bigint('expected_milli', { mode: 'number' }).notNull(),
    productUnitId: uuid('product_unit_id').notNull(),
    enteredMilli: bigint('entered_milli', { mode: 'number' }).notNull(),
  },
  (t) => [
    primaryKey({ name: 'stock_count_lines_pkey', columns: [t.countId, t.productId] }),
    foreignKey({
      name: 'stock_count_lines_count_fkey',
      columns: [t.businessId, t.countId],
      foreignColumns: [stockCounts.businessId, stockCounts.id],
    }),
    foreignKey({
      name: 'stock_count_lines_product_fkey',
      columns: [t.businessId, t.productId],
      foreignColumns: [products.businessId, products.id],
    }),
    check('stock_count_lines_counted', sql`${t.countedMilli} >= 0`),
  ],
);

export const stockMovements = pgTable(
  'stock_movements',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    locationId: uuid('location_id').notNull(),
    productId: uuid('product_id').notNull(),
    kind: text('kind').$type<StockMovementKind>().notNull(),
    reason: text('reason').$type<AdjustmentReason>(),
    /** Signed: in is positive, out negative. */
    quantityMilli: bigint('quantity_milli', { mode: 'number' }).notNull(),
    /** The unit the quantity was typed in, as it was then (ADR 0002 snapshot). */
    productUnitId: uuid('product_unit_id').notNull(),
    unitKey: text('unit_key'),
    unitName: text('unit_name'),
    factorMilli: bigint('factor_milli', { mode: 'number' }).notNull(),
    /** The quantity as typed, in that unit, unsigned. */
    enteredMilli: bigint('entered_milli', { mode: 'number' }).notNull(),
    /** Opening stock only: santim per unit typed. */
    unitCostSantim: bigint('unit_cost_santim', { mode: 'number' }),
    note: text('note'),
    countId: uuid('count_id'),
    /** What sold it, or brought it back (slice 5 spec §4.4). */
    saleLineId: uuid('sale_line_id'),
    returnLineId: uuid('return_line_id'),
    /** The balance after this movement (history, spec §3.5). */
    balanceMilli: bigint('balance_milli', { mode: 'number' }).notNull(),
    /** The balance version this movement produced (spec §8): phones use it not to count it twice. */
    balanceVersion: integer('balance_version').notNull(),
    actorUserId: uuid('actor_user_id')
      .notNull()
      .references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    /** The phone's time when it was made. */
    occurredAt: tstz('occurred_at').notNull(),
    createdAt: createdAt(),
  },
  (t) => [
    unique('stock_movements_business_id_key').on(t.businessId, t.id),
    foreignKey({
      name: 'stock_movements_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    foreignKey({
      name: 'stock_movements_product_fkey',
      columns: [t.businessId, t.productId],
      foreignColumns: [products.businessId, products.id],
    }),
    foreignKey({
      name: 'stock_movements_unit_fkey',
      columns: [t.businessId, t.productUnitId],
      foreignColumns: [productUnits.businessId, productUnits.id],
    }),
    foreignKey({
      name: 'stock_movements_count_fkey',
      columns: [t.businessId, t.countId],
      foreignColumns: [stockCounts.businessId, stockCounts.id],
    }),
    // One opening stock per product and location (spec §4.6).
    uniqueIndex('stock_movements_opening_key')
      .on(t.locationId, t.productId)
      .where(sql`${t.kind} = 'opening'`),
    // History, in the order the balance changed. Unique: each movement makes one version.
    uniqueIndex('stock_movements_version_key').on(t.locationId, t.productId, t.balanceVersion),
    check('stock_movements_kind', sql`${t.kind} in ('opening', 'adjustment', 'count', 'sale', 'return')`),
    check('stock_movements_nonzero', sql`${t.quantityMilli} <> 0`),
    check('stock_movements_unit_named', sql`(${t.unitKey} is null) <> (${t.unitName} is null)`),
    check('stock_movements_reason', sql`(${t.kind} = 'adjustment') = (${t.reason} is not null)`),
    check('stock_movements_cost', sql`${t.unitCostSantim} is null or (${t.kind} = 'opening' and ${t.unitCostSantim} >= 0)`),
    check('stock_movements_count', sql`(${t.kind} = 'count') = (${t.countId} is not null)`),
    foreignKey({
      name: 'stock_movements_sale_line_fkey',
      columns: [t.businessId, t.saleLineId],
      foreignColumns: [saleLines.businessId, saleLines.id],
    }),
    foreignKey({
      name: 'stock_movements_return_line_fkey',
      columns: [t.businessId, t.returnLineId],
      foreignColumns: [saleReturnLines.businessId, saleReturnLines.id],
    }),
    check('stock_movements_sale', sql`(${t.kind} = 'sale') = (${t.saleLineId} is not null)`),
    check('stock_movements_return', sql`(${t.kind} = 'return') = (${t.returnLineId} is not null)`),
  ],
);

/** The sum of a product's movements at a location, kept by the server with each movement. */
export const stockBalances = pgTable(
  'stock_balances',
  {
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    locationId: uuid('location_id').notNull(),
    productId: uuid('product_id').notNull(),
    quantityMilli: bigint('quantity_milli', { mode: 'number' }).notNull(),
    /** Raised by one with each movement. */
    version: integer('version').notNull(),
    updatedAt: tstz('updated_at').notNull().defaultNow(),
  },
  (t) => [
    primaryKey({ name: 'stock_balances_pkey', columns: [t.locationId, t.productId] }),
    foreignKey({
      name: 'stock_balances_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    foreignKey({
      name: 'stock_balances_product_fkey',
      columns: [t.businessId, t.productId],
      foreignColumns: [products.businessId, products.id],
    }),
  ],
);

export type StockMovement = typeof stockMovements.$inferSelect;
export type StockBalance = typeof stockBalances.$inferSelect;
