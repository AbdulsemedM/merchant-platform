import { z } from 'zod';
import { UNIT_KEYS } from '../catalog/catalog.schemas.js';
import { customerChange } from '../customers/customers.schemas.js';
import { balanceResponse, movementResponse } from '../stock/stock.schemas.js';
import { noRepeats, number, occurredAt, paymentResponse, paymentSchema, santim, text } from './payments.js';

const milli = z.number().int().min(1).max(1_000_000_000_000);

const saleLineSchema = z
  .strictObject({
    id: z.uuid(),
    productId: z.uuid(),
    productName: text(120),
    productUnitId: z.uuid(),
    unitKey: z.enum(UNIT_KEYS).nullable(),
    unitName: text(60).nullable(),
    factorMilli: z.number().int().min(1).max(1_000_000_000),
    /** Thousandths of the unit sold. */
    quantityMilli: milli,
    /** The price the phone had; null when none was set. */
    listPriceSantim: santim.nullable(),
    priceSantim: santim,
    priceReason: text(500).nullable().optional(),
    amountSantim: santim,
    discountSantim: santim,
    /** The tax rate on this line; 0 when exempt or without a tax. */
    taxRateBp: z.number().int().min(0).max(10_000),
    taxSantim: santim,
    totalSantim: santim,
  })
  .refine((l) => (l.unitKey === null) !== (l.unitName === null), { path: ['unitKey'], message: 'A unit has a key or a name.' });

/** A completed sale, as it was made on the phone (slice 5 spec §4.1). */
export const createSaleSchema = z
  .strictObject({
    id: z.uuid(),
    locationId: z.uuid(),
    number,
    priceLevelId: z.uuid(),
    /** The business's tax as the phone knew it; null for none. */
    taxName: text(40).nullable(),
    taxIncluded: z.boolean(),
    discountSantim: santim,
    discountReason: text(500).nullable().optional(),
    note: text(500).nullable().optional(),
    taxSantim: santim,
    totalSantim: santim,
    /** Who bought it, and their name as it was. Left out for a walk-in customer (slice 6 spec §4.3). */
    customerId: z.uuid().nullable().optional(),
    customerName: text(120).nullable().optional(),
    /** The part left unpaid: payments + credit = total. */
    creditSantim: santim.default(0),
    lines: z.array(saleLineSchema).min(1).max(500),
    payments: z.array(paymentSchema).max(10),
    occurredAt,
  })
  .refine((s) => noRepeats(s.lines.map((l) => l.id)), { path: ['lines'], message: 'A line id is used twice.' })
  .refine((s) => noRepeats(s.payments.map((p) => p.id)), { path: ['payments'], message: 'A payment id is used twice.' })
  .refine((s) => (s.customerId == null) === (s.customerName == null), { path: ['customerName'], message: 'A customer has an id and a name.' })
  .refine((s) => s.taxName !== null || s.lines.every((l) => l.taxRateBp === 0), { path: ['taxName'], message: 'A tax rate needs a tax.' });
export type CreateSaleBody = z.infer<typeof createSaleSchema>;

/** Goods given back, and the money for them (slice 5 spec §4.6). */
export const createReturnSchema = z
  .strictObject({
    id: z.uuid(),
    saleId: z.uuid(),
    /** The sale's location. */
    locationId: z.uuid(),
    number,
    reason: text(500),
    taxSantim: santim,
    totalSantim: santim,
    /** The part taken off what the customer owes: money given back + credit = total (slice 6 spec §4.5). */
    creditSantim: santim.default(0),
    lines: z
      .array(
        z.strictObject({
          id: z.uuid(),
          saleLineId: z.uuid(),
          quantityMilli: milli,
          /** Whether the goods went back to stock. */
          restock: z.boolean(),
          taxSantim: santim,
          totalSantim: santim,
        }),
      )
      .min(1)
      .max(500),
    /** How the money was given back: positive amounts. */
    payments: z.array(paymentSchema).max(10),
    occurredAt,
  })
  .refine((r) => noRepeats(r.lines.map((l) => l.id)) && noRepeats(r.lines.map((l) => l.saleLineId)), {
    path: ['lines'],
    message: 'A line is returned once per return.',
  })
  .refine((r) => noRepeats(r.payments.map((p) => p.id)), { path: ['payments'], message: 'A payment id is used twice.' });
export type CreateReturnBody = z.infer<typeof createReturnSchema>;

export const listSalesQuerySchema = z.strictObject({
  locationId: z.uuid(),
  /** Sales made at or after, and before. */
  from: occurredAt.optional(),
  to: occurredAt.optional(),
  /** Part of a sale number. */
  number: z
    .string()
    .trim()
    .toUpperCase()
    .regex(/^[A-Z0-9-]{1,30}$/)
    .optional(),
  /** A sale id: older ones only. */
  before: z.uuid().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});
export type ListSalesQuery = z.infer<typeof listSalesQuerySchema>;

export const returnResponse = z.object({
  id: z.uuid(),
  saleId: z.uuid(),
  locationId: z.uuid(),
  number: z.string(),
  numberRepeated: z.boolean(),
  reason: z.string(),
  taxSantim: z.number().int(),
  totalSantim: z.number().int(),
  /** The part taken off what the customer owes. */
  creditSantim: z.number().int(),
  actorUserId: z.uuid(),
  actorName: z.string().nullable(),
  occurredAt: z.iso.datetime(),
  createdAt: z.iso.datetime(),
  lines: z.array(
    z.object({
      id: z.uuid(),
      saleLineId: z.uuid(),
      quantityMilli: z.number().int(),
      restock: z.boolean(),
      taxSantim: z.number().int(),
      totalSantim: z.number().int(),
    }),
  ),
  payments: z.array(paymentResponse),
});

const saleSummary = z.object({
  id: z.uuid(),
  locationId: z.uuid(),
  number: z.string(),
  /** Another sale or return arrived with this number first. */
  numberRepeated: z.boolean(),
  priceLevelId: z.uuid(),
  discountSantim: z.number().int(),
  discountReason: z.string().nullable(),
  taxName: z.string().nullable(),
  taxIncluded: z.boolean(),
  taxSantim: z.number().int(),
  totalSantim: z.number().int(),
  /** Given back so far. */
  returnedSantim: z.number().int(),
  customerId: z.uuid().nullable(),
  customerName: z.string().nullable(),
  /** The part left unpaid when it was made. */
  creditSantim: z.number().int(),
  note: z.string().nullable(),
  actorUserId: z.uuid(),
  actorName: z.string().nullable(),
  occurredAt: z.iso.datetime(),
  createdAt: z.iso.datetime(),
});

export const saleResponse = saleSummary.extend({
  lines: z.array(
    z.object({
      id: z.uuid(),
      productId: z.uuid(),
      productName: z.string(),
      productUnitId: z.uuid(),
      unitKey: z.string().nullable(),
      unitName: z.string().nullable(),
      factorMilli: z.number().int(),
      quantityMilli: z.number().int(),
      listPriceSantim: z.number().int().nullable(),
      /** The price set on the server when the sale arrived, if it wasn't the phone's. */
      serverPriceSantim: z.number().int().nullable(),
      priceSantim: z.number().int(),
      priceReason: z.string().nullable(),
      amountSantim: z.number().int(),
      discountSantim: z.number().int(),
      taxRateBp: z.number().int(),
      taxSantim: z.number().int(),
      totalSantim: z.number().int(),
    }),
  ),
  payments: z.array(paymentResponse),
  returns: z.array(returnResponse),
});

/** What the phone needs to settle its stock (slice 4 spec §8): each movement's version, and the balances now. */
const stock = { movements: z.array(movementResponse), balances: z.array(balanceResponse) };
/** What it changed for its customer; null for a walk-in sale. */
const customer = customerChange.nullable();
export const createSaleResponse = z.object({ sale: saleResponse, ...stock, customer });
export const createReturnResponse = z.object({ return: returnResponse, ...stock, customer });
export const listSalesResponse = z.object({
  sales: z.array(saleSummary),
  /** Pass as `before` for the next page; null at the oldest. */
  next: z.uuid().nullable(),
});
