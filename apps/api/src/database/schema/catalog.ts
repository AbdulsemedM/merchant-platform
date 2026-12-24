/**
 * Catalog tables (slice 3 spec §6). Tenant tables: each has `business_id` and
 * an RLS policy in its migration. Master data: every row carries a `version`
 * (ADR 0001) and is archived, never deleted, because history refers to it.
 */
import { sql } from 'drizzle-orm';
import { bigint, boolean, check, foreignKey, integer, pgTable, text, unique, uniqueIndex, uuid } from 'drizzle-orm/pg-core';
import { createdAt, tstz } from './columns.js';
import { businesses, locations } from './tenancy.js';

const updatedAt = () => tstz('updated_at').notNull().defaultNow();

export const productCategories = pgTable(
  'product_categories',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    name: text('name').notNull(),
    sort: integer('sort').notNull().default(0),
    archivedAt: tstz('archived_at'),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
    version: integer('version').notNull().default(1),
  },
  (t) => [
    unique('product_categories_business_id_key').on(t.businessId, t.id),
    check('product_categories_name_present', sql`length(btrim(${t.name})) > 0`),
  ],
);

export const products = pgTable(
  'products',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    name: text('name').notNull(),
    categoryId: uuid('category_id'),
    /** Optional SKU: upper-case letters, digits and dashes; unique among active products. */
    code: text('code'),
    /** Left out of the business's tax, when it has one (slice 3 spec §4.11). */
    taxExempt: boolean('tax_exempt').notNull().default(false),
    /** Below this, in base thousandths, the product is low at a location (slice 4 spec §3.4). */
    lowStockMilli: bigint('low_stock_milli', { mode: 'number' }),
    archivedAt: tstz('archived_at'),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
    /** Covers the product and its units: they are written and pulled together. */
    version: integer('version').notNull().default(1),
  },
  (t) => [
    unique('products_business_id_key').on(t.businessId, t.id),
    uniqueIndex('products_business_code_key').on(t.businessId, t.code).where(sql`${t.code} is not null and ${t.archivedAt} is null`),
    foreignKey({
      name: 'products_category_fkey',
      columns: [t.businessId, t.categoryId],
      foreignColumns: [productCategories.businessId, productCategories.id],
    }),
    check('products_name_present', sql`length(btrim(${t.name})) > 0`),
    check('products_code_format', sql`${t.code} ~ '^[A-Z0-9-]{1,20}$'`),
    check('products_low_stock', sql`${t.lowStockMilli} is null or ${t.lowStockMilli} >= 0`),
  ],
);

/**
 * A product's units. Quantities are thousandths of the base unit (ADR 0002):
 * the base unit's factor is 1000, a carton of 12 is 12000.
 */
export const productUnits = pgTable(
  'product_units',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    productId: uuid('product_id').notNull(),
    /** A unit from the app's list (`carton`), shown in each person's language; or null with `name` set. */
    unitKey: text('unit_key'),
    /** A unit typed by the merchant, shown as typed. */
    name: text('name'),
    factorMilli: bigint('factor_milli', { mode: 'number' }).notNull(),
    isBase: boolean('is_base').notNull().default(false),
    sort: integer('sort').notNull().default(0),
    archivedAt: tstz('archived_at'),
  },
  (t) => [
    unique('product_units_business_id_key').on(t.businessId, t.id),
    foreignKey({
      name: 'product_units_product_fkey',
      columns: [t.businessId, t.productId],
      foreignColumns: [products.businessId, products.id],
    }),
    uniqueIndex('product_units_one_base_key').on(t.productId).where(sql`${t.isBase}`),
    check('product_units_key_or_name', sql`(${t.unitKey} is null) <> (${t.name} is null)`),
    check('product_units_factor_positive', sql`${t.factorMilli} >= 1`),
    check('product_units_base_factor', sql`not ${t.isBase} or (${t.factorMilli} = 1000 and ${t.archivedAt} is null)`),
  ],
);

export const priceLevels = pgTable(
  'price_levels',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    /** `retail` or `wholesale` for the levels every business starts with, until renamed; null when `name` is set. */
    levelKey: text('level_key'),
    name: text('name'),
    sort: integer('sort').notNull().default(0),
    archivedAt: tstz('archived_at'),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
    version: integer('version').notNull().default(1),
  },
  (t) => [
    unique('price_levels_business_id_key').on(t.businessId, t.id),
    check('price_levels_key_or_name', sql`(${t.levelKey} is null) <> (${t.name} is null)`),
  ],
);

/**
 * One price per unit, level and location (null: the business price). The id is
 * derived from those three (`priceId`), so phones that set the same price
 * offline write to the same row. A cleared price stays, with a null amount.
 */
export const productPrices = pgTable(
  'product_prices',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    productUnitId: uuid('product_unit_id').notNull(),
    priceLevelId: uuid('price_level_id').notNull(),
    locationId: uuid('location_id'),
    /** Santim (ADR 0002). Null when cleared. */
    priceSantim: bigint('price_santim', { mode: 'number' }),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
    version: integer('version').notNull().default(1),
  },
  (t) => [
    unique('product_prices_scope_key').on(t.productUnitId, t.priceLevelId, t.locationId).nullsNotDistinct(),
    foreignKey({
      name: 'product_prices_unit_fkey',
      columns: [t.businessId, t.productUnitId],
      foreignColumns: [productUnits.businessId, productUnits.id],
    }),
    foreignKey({
      name: 'product_prices_level_fkey',
      columns: [t.businessId, t.priceLevelId],
      foreignColumns: [priceLevels.businessId, priceLevels.id],
    }),
    foreignKey({
      name: 'product_prices_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    check('product_prices_not_negative', sql`${t.priceSantim} >= 0`),
  ],
);

export type ProductCategory = typeof productCategories.$inferSelect;
export type Product = typeof products.$inferSelect;
export type ProductUnit = typeof productUnits.$inferSelect;
export type PriceLevel = typeof priceLevels.$inferSelect;
export type ProductPrice = typeof productPrices.$inferSelect;
