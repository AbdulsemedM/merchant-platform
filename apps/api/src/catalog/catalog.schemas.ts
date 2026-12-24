import { z } from 'zod';

/** Units the app lists, named in each person's language (slice 3 spec §4.3). */
export const UNIT_KEYS = ['piece', 'bottle', 'packet', 'carton', 'sack', 'kg', 'gram', 'litre', 'metre', 'dozen', 'bundle'] as const;
/** The levels every business starts with, named in each person's language until renamed (§4.4). */
export const LEVEL_KEYS = ['retail', 'wholesale'] as const;

/** Active price levels a business may have (§4.4). */
export const MAX_ACTIVE_PRICE_LEVELS = 5;

const name = z.string().trim().min(1).max(120);
const sort = z.number().int().min(0).max(100_000);
/** Santim (ADR 0002): whole numbers only, within what JSON carries exactly. */
const santim = z.number().int().min(0).max(Number.MAX_SAFE_INTEGER);
const code = z
  .string()
  .trim()
  .transform((s) => s.toUpperCase())
  .pipe(z.string().regex(/^[A-Z0-9-]{1,20}$/, 'Up to 20 letters, digits or dashes'));

// ---- Products and units ---------------------------------------------------

const unitBody = z
  .strictObject({
    id: z.uuid(),
    key: z.enum(UNIT_KEYS).nullable().optional(),
    name: z.string().trim().min(1).max(40).nullable().optional(),
    /** Thousandths of the base unit per unit: 1000 for the base unit, 12000 for a carton of 12 (ADR 0002). */
    factorMilli: z.number().int().min(1).max(1_000_000_000),
    isBase: z.boolean(),
    sort: sort.default(0),
    archived: z.boolean().default(false),
  })
  .refine((u) => (u.key == null) !== (u.name == null), { message: 'Give a unit key or a name, not both.' });
export type UnitBody = z.infer<typeof unitBody>;

const units = z.array(unitBody).min(1).max(20);

export const createProductSchema = z.strictObject({
  id: z.uuid(),
  name,
  categoryId: z.uuid().nullable().optional(),
  code: code.nullable().optional(),
  taxExempt: z.boolean().default(false),
  /** Low below this, in thousandths of the base unit (slice 4 spec §3.4). */
  lowStockMilli: z.number().int().min(0).max(Number.MAX_SAFE_INTEGER).nullable().optional(),
  units,
});
export type CreateProductBody = z.infer<typeof createProductSchema>;

export const updateProductSchema = z.strictObject({
  name: name.optional(),
  categoryId: z.uuid().nullable().optional(),
  code: code.nullable().optional(),
  taxExempt: z.boolean().optional(),
  lowStockMilli: z.number().int().min(0).max(Number.MAX_SAFE_INTEGER).nullable().optional(),
  archived: z.boolean().optional(),
  /** Every unit the product has, new ones included. A unit is archived, never left out (§4.2). */
  units: units.optional(),
});
export type UpdateProductBody = z.infer<typeof updateProductSchema>;

export const unitResponse = z.object({
  id: z.uuid(),
  key: z.enum(UNIT_KEYS).nullable(),
  name: z.string().nullable(),
  factorMilli: z.number().int(),
  isBase: z.boolean(),
  sort: z.number().int(),
  archived: z.boolean(),
});

export const productResponse = z.object({
  id: z.uuid(),
  name: z.string(),
  categoryId: z.uuid().nullable(),
  code: z.string().nullable(),
  taxExempt: z.boolean(),
  lowStockMilli: z.number().int().nullable(),
  archived: z.boolean(),
  units: z.array(unitResponse),
  version: z.number().int(),
});

// ---- Prices ---------------------------------------------------------------

export const putPriceSchema = z.strictObject({
  productUnitId: z.uuid(),
  priceLevelId: z.uuid(),
  /** Null: the business price. Otherwise this location's own price (§4.5). */
  locationId: z.uuid().nullable(),
  /** Null clears the price. */
  priceSantim: santim.nullable(),
});
export type PutPriceBody = z.infer<typeof putPriceSchema>;

export const priceResponse = z.object({
  id: z.uuid(),
  productUnitId: z.uuid(),
  priceLevelId: z.uuid(),
  locationId: z.uuid().nullable(),
  priceSantim: z.number().int().nullable(),
  version: z.number().int(),
});

// ---- Categories -----------------------------------------------------------

export const createCategorySchema = z.strictObject({ id: z.uuid(), name: z.string().trim().min(1).max(60), sort: sort.default(0) });
export type CreateCategoryBody = z.infer<typeof createCategorySchema>;

export const updateCategorySchema = z.strictObject({
  name: z.string().trim().min(1).max(60).optional(),
  sort: sort.optional(),
  archived: z.boolean().optional(),
});
export type UpdateCategoryBody = z.infer<typeof updateCategorySchema>;

export const categoryResponse = z.object({
  id: z.uuid(),
  name: z.string(),
  sort: z.number().int(),
  archived: z.boolean(),
  version: z.number().int(),
});

// ---- Price levels ---------------------------------------------------------

export const createPriceLevelSchema = z.strictObject({ id: z.uuid(), name: z.string().trim().min(1).max(40), sort: sort.default(0) });
export type CreatePriceLevelBody = z.infer<typeof createPriceLevelSchema>;

export const updatePriceLevelSchema = z.strictObject({
  /** A new name replaces the built-in one (`key` becomes null). */
  name: z.string().trim().min(1).max(40).optional(),
  sort: sort.optional(),
  archived: z.boolean().optional(),
});
export type UpdatePriceLevelBody = z.infer<typeof updatePriceLevelSchema>;

export const priceLevelResponse = z.object({
  id: z.uuid(),
  key: z.enum(LEVEL_KEYS).nullable(),
  name: z.string().nullable(),
  sort: z.number().int(),
  archived: z.boolean(),
  version: z.number().int(),
});
