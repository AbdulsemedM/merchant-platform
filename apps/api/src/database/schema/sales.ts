/**
 * Sales, returns and payments (slice 5 spec §6). Tenant tables: each has
 * `business_id` and an RLS policy in its migration. Append-only: a completed
 * sale is a fact, corrected by a return, never edited. Lines keep names,
 * factors and prices as they were on the phone (ADR 0001 §8, ADR 0002).
 */
import { sql } from 'drizzle-orm';
import { bigint, boolean, check, foreignKey, index, integer, pgTable, text, unique, uuid } from 'drizzle-orm/pg-core';
import { priceLevels, products, productUnits } from './catalog.js';
import { createdAt, tstz } from './columns.js';
import { customerPayments, customers } from './customers.js';
import { devices, users } from './identity.js';
import { businesses, locations } from './tenancy.js';

/** Recorded, not integrated (D-018). */
export const PAYMENT_METHODS = ['cash', 'telebirr', 'cbe_birr', 'bank', 'other'] as const;
export type PaymentMethod = (typeof PAYMENT_METHODS)[number];

const santim = (name: string) => bigint(name, { mode: 'number' });
const milli = santim;
const businessId = () =>
  uuid('business_id')
    .notNull()
    .references(() => businesses.id);
/** Who made it, on which phone, and when by that phone's clock. */
const made = () => ({
  actorUserId: uuid('actor_user_id')
    .notNull()
    .references(() => users.id),
  deviceId: uuid('device_id').references(() => devices.id),
  occurredAt: tstz('occurred_at').notNull(),
  createdAt: createdAt(),
});
/** `MK1-D03-000123` (§4.5), its counter, and whether it arrived twice: recorded all the same. */
const numbered = () => ({
  number: text('number').notNull(),
  counter: bigint('counter', { mode: 'number' }).notNull(),
  numberRepeated: boolean('number_repeated').notNull().default(false),
});

export const sales = pgTable(
  'sales',
  {
    id: uuid('id').primaryKey(),
    businessId: businessId(),
    locationId: uuid('location_id').notNull(),
    ...numbered(),
    priceLevelId: uuid('price_level_id').notNull(),
    discountSantim: santim('discount_santim').notNull(),
    discountReason: text('discount_reason'),
    /** The business's tax as the phone knew it; null for none. */
    taxName: text('tax_name'),
    taxIncluded: boolean('tax_included').notNull(),
    taxSantim: santim('tax_santim').notNull(),
    totalSantim: santim('total_santim').notNull(),
    /** Who bought it, if they were chosen, and their name as it was; the part left unpaid (slice 6 spec §4.3). */
    customerId: uuid('customer_id'),
    customerName: text('customer_name'),
    creditSantim: santim('credit_santim').notNull().default(0),
    note: text('note'),
    ...made(),
  },
  (t) => [
    unique('sales_business_id_key').on(t.businessId, t.id),
    index('sales_location_idx').on(t.locationId, t.occurredAt, t.id),
    index('sales_number_idx').on(t.businessId, t.number),
    index('sales_counter_idx').on(t.businessId, t.deviceId, t.counter),
    foreignKey({
      name: 'sales_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    foreignKey({
      name: 'sales_price_level_fkey',
      columns: [t.businessId, t.priceLevelId],
      foreignColumns: [priceLevels.businessId, priceLevels.id],
    }),
    foreignKey({
      name: 'sales_customer_fkey',
      columns: [t.businessId, t.customerId],
      foreignColumns: [customers.businessId, customers.id],
    }),
    check('sales_customer', sql`(${t.customerId} is null) = (${t.customerName} is null)`),
    check('sales_credit', sql`${t.creditSantim} between 0 and ${t.totalSantim} and (${t.creditSantim} = 0 or ${t.customerId} is not null)`),
    check('sales_amounts', sql`${t.discountSantim} >= 0 and ${t.taxSantim} >= 0 and ${t.totalSantim} >= ${t.taxSantim}`),
  ],
);

export const saleLines = pgTable(
  'sale_lines',
  {
    id: uuid('id').primaryKey(),
    saleId: uuid('sale_id').notNull(),
    businessId: businessId(),
    position: integer('position').notNull(),
    productId: uuid('product_id').notNull(),
    productName: text('product_name').notNull(),
    productUnitId: uuid('product_unit_id').notNull(),
    unitKey: text('unit_key'),
    unitName: text('unit_name'),
    factorMilli: milli('factor_milli').notNull(),
    /** Thousandths of the unit sold. */
    quantityMilli: milli('quantity_milli').notNull(),
    /** The price set on the phone; null when none was and the person typed one. */
    listPriceSantim: santim('list_price_santim'),
    /** The price set on the server when the sale arrived, if it wasn't the phone's (§4.3). */
    serverPriceSantim: santim('server_price_santim'),
    priceSantim: santim('price_santim').notNull(),
    priceReason: text('price_reason'),
    amountSantim: santim('amount_santim').notNull(),
    /** This line's part of the sale's discount. */
    discountSantim: santim('discount_santim').notNull(),
    taxRateBp: integer('tax_rate_bp').notNull(),
    taxSantim: santim('tax_santim').notNull(),
    totalSantim: santim('total_santim').notNull(),
  },
  (t) => [
    unique('sale_lines_business_id_key').on(t.businessId, t.id),
    unique('sale_lines_position_key').on(t.saleId, t.position),
    foreignKey({ name: 'sale_lines_sale_fkey', columns: [t.businessId, t.saleId], foreignColumns: [sales.businessId, sales.id] }),
    foreignKey({
      name: 'sale_lines_product_fkey',
      columns: [t.businessId, t.productId],
      foreignColumns: [products.businessId, products.id],
    }),
    foreignKey({
      name: 'sale_lines_unit_fkey',
      columns: [t.businessId, t.productUnitId],
      foreignColumns: [productUnits.businessId, productUnits.id],
    }),
    check('sale_lines_quantity', sql`${t.quantityMilli} > 0 and ${t.factorMilli} > 0`),
    check('sale_lines_unit_named', sql`(${t.unitKey} is null) <> (${t.unitName} is null)`),
    check(
      'sale_lines_amounts',
      sql`${t.priceSantim} >= 0 and ${t.discountSantim} between 0 and ${t.amountSantim} and ${t.taxSantim} >= 0 and ${t.totalSantim} >= ${t.taxSantim}`,
    ),
    check('sale_lines_tax_rate', sql`${t.taxRateBp} between 0 and 10000`),
  ],
);

export const saleReturns = pgTable(
  'sale_returns',
  {
    id: uuid('id').primaryKey(),
    businessId: businessId(),
    saleId: uuid('sale_id').notNull(),
    locationId: uuid('location_id').notNull(),
    ...numbered(),
    reason: text('reason').notNull(),
    taxSantim: santim('tax_santim').notNull(),
    totalSantim: santim('total_santim').notNull(),
    /** The part taken off what the customer owes; the rest was given back in money (slice 6 spec §4.5). */
    creditSantim: santim('credit_santim').notNull().default(0),
    ...made(),
  },
  (t) => [
    unique('sale_returns_business_id_key').on(t.businessId, t.id),
    index('sale_returns_sale_idx').on(t.saleId),
    index('sale_returns_number_idx').on(t.businessId, t.number),
    index('sale_returns_counter_idx').on(t.businessId, t.deviceId, t.counter),
    foreignKey({ name: 'sale_returns_sale_fkey', columns: [t.businessId, t.saleId], foreignColumns: [sales.businessId, sales.id] }),
    foreignKey({
      name: 'sale_returns_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    check('sale_returns_credit', sql`${t.creditSantim} between 0 and ${t.totalSantim}`),
    check('sale_returns_amounts', sql`${t.taxSantim} >= 0 and ${t.totalSantim} >= ${t.taxSantim}`),
  ],
);

export const saleReturnLines = pgTable(
  'sale_return_lines',
  {
    id: uuid('id').primaryKey(),
    returnId: uuid('return_id').notNull(),
    businessId: businessId(),
    saleLineId: uuid('sale_line_id').notNull(),
    /** Thousandths of the unit sold. */
    quantityMilli: milli('quantity_milli').notNull(),
    /** Whether the goods went back to stock; broken ones don't. */
    restock: boolean('restock').notNull(),
    taxSantim: santim('tax_santim').notNull(),
    totalSantim: santim('total_santim').notNull(),
  },
  (t) => [
    unique('sale_return_lines_business_id_key').on(t.businessId, t.id),
    unique('sale_return_lines_once_key').on(t.returnId, t.saleLineId),
    index('sale_return_lines_sale_line_idx').on(t.saleLineId),
    foreignKey({
      name: 'sale_return_lines_return_fkey',
      columns: [t.businessId, t.returnId],
      foreignColumns: [saleReturns.businessId, saleReturns.id],
    }),
    foreignKey({
      name: 'sale_return_lines_sale_line_fkey',
      columns: [t.businessId, t.saleLineId],
      foreignColumns: [saleLines.businessId, saleLines.id],
    }),
    check('sale_return_lines_amounts', sql`${t.quantityMilli} > 0 and ${t.taxSantim} >= 0 and ${t.totalSantim} >= ${t.taxSantim}`),
  ],
);

/** Money in (positive: a sale, or a debt collected) or given back (negative: a return, or a cancelled payment). */
export const payments = pgTable(
  'payments',
  {
    id: uuid('id').primaryKey(),
    businessId: businessId(),
    locationId: uuid('location_id').notNull(),
    saleId: uuid('sale_id'),
    returnId: uuid('return_id'),
    customerPaymentId: uuid('customer_payment_id'),
    method: text('method').$type<PaymentMethod>().notNull(),
    amountSantim: santim('amount_santim').notNull(),
    /** Cash only: what the customer gave; the change is the difference. */
    tenderedSantim: santim('tendered_santim'),
    /** A transfer's number, as typed. */
    reference: text('reference'),
    ...made(),
  },
  (t) => [
    index('payments_sale_idx').on(t.saleId),
    index('payments_return_idx').on(t.returnId),
    index('payments_customer_payment_idx').on(t.customerPaymentId),
    index('payments_location_idx').on(t.locationId, t.occurredAt),
    foreignKey({
      name: 'payments_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    foreignKey({ name: 'payments_sale_fkey', columns: [t.businessId, t.saleId], foreignColumns: [sales.businessId, sales.id] }),
    foreignKey({
      name: 'payments_return_fkey',
      columns: [t.businessId, t.returnId],
      foreignColumns: [saleReturns.businessId, saleReturns.id],
    }),
    foreignKey({
      name: 'payments_customer_payment_fkey',
      columns: [t.businessId, t.customerPaymentId],
      foreignColumns: [customerPayments.businessId, customerPayments.id],
    }),
    check('payments_method', sql`${t.method} in ('cash', 'telebirr', 'cbe_birr', 'bank', 'other')`),
    check('payments_for', sql`num_nonnulls(${t.saleId}, ${t.returnId}, ${t.customerPaymentId}) = 1`),
    check('payments_direction', sql`case when ${t.saleId} is not null then ${t.amountSantim} > 0 when ${t.returnId} is not null then ${t.amountSantim} < 0 else ${t.amountSantim} <> 0 end`),
    check('payments_tendered', sql`${t.tenderedSantim} is null or (${t.method} = 'cash' and ${t.tenderedSantim} >= ${t.amountSantim})`),
  ],
);

export type Sale = typeof sales.$inferSelect;
export type SaleLine = typeof saleLines.$inferSelect;
export type SaleReturn = typeof saleReturns.$inferSelect;
export type SaleReturnLine = typeof saleReturnLines.$inferSelect;
export type Payment = typeof payments.$inferSelect;
