import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, desc, eq, gte, inArray, isNull, like, lt, or, type SQL, sql } from 'drizzle-orm';
import { can, type Permission } from '../access/permissions.js';
import { audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import { balanceFeed as customerBalanceFeed, customerAnswer, recordEntry, requireCustomer } from '../customers/ledger.js';
import {
  businesses,
  locations,
  type Payment,
  payments,
  priceLevels,
  productPrices,
  products,
  productUnits,
  quarantinedCommands,
  type Sale,
  type SaleLine,
  saleLines,
  type SaleReturn,
  type SaleReturnLine,
  saleReturnLines,
  saleReturns,
  sales,
  type StockBalance,
  stockBalances,
  type StockMovement,
  stockMovements,
  users,
} from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { assertFactor, balanceFeed, recordMovement, toBalanceResponse, toBaseMilli, toMovementResponse, unprocessable } from '../stock/ledger.js';
import { appendFeed, command, idempotent, quarantine, type WriteRequest, type WriteResult } from '../sync/write.js';
import { paid, pay, takeNumber, toPaymentResponse } from './payments.js';
import { isReturnShare, saleAmounts } from './sale-math.js';
import type { CreateReturnBody, CreateSaleBody, ListSalesQuery } from './sales.schemas.js';

/** Command entities, as quarantine stores them. */
export const SALES = 'sales';
export const SALE_RETURNS = 'sale-returns';

/** Changing a set price, giving a discount (slice 5 spec §4.3) or leaving some unpaid (slice 6 §4.3) needs more than selling. */
export function salePermissions(body: CreateSaleBody): Permission[] {
  const bargained = body.discountSantim > 0 || body.lines.some((l) => l.listPriceSantim !== null && l.priceSantim !== l.listPriceSantim);
  return ['sales.create', ...(bargained ? (['sales.discount'] as const) : []), ...(body.creditSantim > 0 ? (['sales.credit'] as const) : [])];
}

const toSaleSummary = (s: Sale, actorName: string | null, returnedSantim: number) => ({
  id: s.id,
  locationId: s.locationId,
  number: s.number,
  numberRepeated: s.numberRepeated,
  priceLevelId: s.priceLevelId,
  discountSantim: s.discountSantim,
  discountReason: s.discountReason,
  taxName: s.taxName,
  taxIncluded: s.taxIncluded,
  taxSantim: s.taxSantim,
  totalSantim: s.totalSantim,
  returnedSantim,
  customerId: s.customerId,
  customerName: s.customerName,
  creditSantim: s.creditSantim,
  note: s.note,
  actorUserId: s.actorUserId,
  actorName,
  occurredAt: s.occurredAt.toISOString(),
  createdAt: s.createdAt.toISOString(),
});

const toSaleLineResponse = ({ saleId: _sale, businessId: _business, position: _position, ...line }: SaleLine) => line;

const toReturnResponse = (r: SaleReturn, actorName: string | null, lines: SaleReturnLine[], refunds: Payment[]) => ({
  id: r.id,
  saleId: r.saleId,
  locationId: r.locationId,
  number: r.number,
  numberRepeated: r.numberRepeated,
  reason: r.reason,
  taxSantim: r.taxSantim,
  totalSantim: r.totalSantim,
  creditSantim: r.creditSantim,
  actorUserId: r.actorUserId,
  actorName,
  occurredAt: r.occurredAt.toISOString(),
  createdAt: r.createdAt.toISOString(),
  lines: lines.map((l) => ({
    id: l.id,
    saleLineId: l.saleLineId,
    quantityMilli: l.quantityMilli,
    restock: l.restock,
    taxSantim: l.taxSantim,
    totalSantim: l.totalSantim,
  })),
  payments: refunds.map(toPaymentResponse),
});

const wrongMath = (field: string, sent: number, expected: number | null) =>
  unprocessable('sale_math', 'An amount does not add up.', { field, sent, expected });

const sum = (values: readonly number[]) => values.reduce((a, b) => a + b, 0);
const inProductOrder = (a: { productId: string }, b: { productId: string }) => (a.productId < b.productId ? -1 : a.productId > b.productId ? 1 : 0);

/**
 * Sales and returns (slice 5 spec §4). A completed sale is a fact: it's
 * checked for its own arithmetic and for belonging to this business, never
 * against today's catalog. Each is one command (ADR 0001): its lines,
 * payments and stock movements commit together, once.
 */
@Injectable()
export class SalesService {
  constructor(private readonly db: TenantDb) {}

  /** 201, 200 for a sale already recorded, or 202 quarantined. */
  sell(business: BusinessRequest, body: CreateSaleBody, write: WriteRequest) {
    const spec = {
      entity: SALES,
      entityId: body.id,
      permission: salePermissions(body),
      locationId: body.locationId,
      body,
      occurredAt: body.occurredAt,
    };
    return this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () => command(tx, business, spec, () => this.applySale(tx, business, body))),
    );
  }

  /** 201, 200 for a return already recorded, or 202 quarantined. */
  giveBack(business: BusinessRequest, body: CreateReturnBody, write: WriteRequest) {
    const spec = {
      entity: SALE_RETURNS,
      entityId: body.id,
      permission: 'sales.return' as const,
      locationId: body.locationId,
      body,
      occurredAt: body.occurredAt,
    };
    return this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () =>
        command(tx, business, spec, async () => {
          const held = await this.whyHeld(tx, business, body);
          return held ? quarantine(tx, business, spec, held.reason, held.details) : this.applyReturn(tx, business, body);
        }),
      ),
    );
  }

  /** Records a sale as it was made. Permissions are the caller's to check. */
  async applySale(tx: Tx, business: BusinessRequest, body: CreateSaleBody): Promise<WriteResult> {
    const { businessId } = business.ctx;
    const { actor } = business;
    const [existing] = await tx
      .select()
      .from(sales)
      .where(and(eq(sales.businessId, businessId), eq(sales.id, body.id)));
    if (existing) return { status: 200, body: await this.saleAnswer(tx, business, existing) };

    checkSaleMath(body);
    const server = await this.checkSaleReferences(tx, businessId, body);
    const customer = body.customerId ? await requireCustomer(tx, businessId, body.customerId) : null;
    const { counter, repeated } = await takeNumber(tx, businessId, body.number);

    const [sale] = await tx
      .insert(sales)
      .values({
        id: body.id,
        businessId,
        locationId: body.locationId,
        number: body.number,
        counter,
        numberRepeated: repeated,
        priceLevelId: body.priceLevelId,
        discountSantim: body.discountSantim,
        discountReason: body.discountReason ?? null,
        taxName: body.taxName,
        taxIncluded: body.taxIncluded,
        taxSantim: body.taxSantim,
        totalSantim: body.totalSantim,
        customerId: body.customerId ?? null,
        customerName: body.customerName ?? null,
        creditSantim: body.creditSantim,
        note: body.note ?? null,
        actorUserId: actor.userId,
        deviceId: actor.deviceId,
        occurredAt: body.occurredAt,
      })
      .returning();
    await tx.insert(saleLines).values(
      body.lines.map((l, position) => {
        const now = server.prices.get(l.productUnitId) ?? null;
        return {
          ...l,
          priceReason: l.priceReason ?? null,
          saleId: sale.id,
          businessId,
          position,
          serverPriceSantim: now === l.listPriceSantim ? null : now,
        };
      }),
    );
    await pay(tx, actor, body.payments, { saleId: sale.id, locationId: body.locationId, occurredAt: body.occurredAt }, 1);

    const moved: { movement: StockMovement; balance: StockBalance }[] = [];
    for (const l of [...body.lines].sort(inProductOrder)) {
      moved.push(
        await recordMovement(tx, actor, {
          // The line's id: a phone finds its own movement by it.
          id: l.id,
          locationId: body.locationId,
          productId: l.productId,
          kind: 'sale',
          quantityMilli: -toBaseMilli(l.quantityMilli, l.factorMilli),
          productUnitId: l.productUnitId,
          unitKey: l.unitKey,
          unitName: l.unitName,
          factorMilli: l.factorMilli,
          enteredMilli: l.quantityMilli,
          saleLineId: l.id,
          occurredAt: body.occurredAt,
        }),
      );
    }
    // Last: every command locks its customer after its stock (slice 6 spec §4.6).
    const owed = customer
      ? await recordEntry(tx, actor, {
          id: sale.id,
          customerId: customer.id,
          locationId: sale.locationId,
          kind: 'sale',
          amountSantim: sale.creditSantim,
          saleId: sale.id,
          occurredAt: sale.occurredAt,
        })
      : null;
    // Never refused for its limit: the goods are gone (slice 6 spec §4.3).
    const overLimit = sale.creditSantim > 0 && customer?.creditLimitSantim != null && owed!.balance.balanceSantim > customer.creditLimitSantim;
    await audit(tx, actor, 'sale.create', 'sale', sale.id, null, {
      number: sale.number,
      numberRepeated: repeated,
      locationId: sale.locationId,
      lines: body.lines.length,
      discountSantim: sale.discountSantim,
      totalSantim: sale.totalSantim,
      ...(customer && { customerId: customer.id, creditSantim: sale.creditSantim, overLimit }),
    });
    await appendFeed(tx, actor, [...moved.map((m) => balanceFeed(m.balance)), ...(owed ? [customerBalanceFeed(owed.balance)] : [])]);
    return { status: 201, body: await this.saleAnswer(tx, business, sale) };
  }

  /**
   * Records a return as it was made. One that gives back more than was sold
   * gets here only when the owner accepted it (§4.7).
   */
  async applyReturn(tx: Tx, business: BusinessRequest, body: CreateReturnBody): Promise<WriteResult> {
    const { businessId } = business.ctx;
    const { actor } = business;
    const [existing] = await tx
      .select()
      .from(saleReturns)
      .where(and(eq(saleReturns.businessId, businessId), eq(saleReturns.id, body.id)));
    if (existing) return { status: 200, body: await this.returnAnswer(tx, business, existing) };

    const { sale, sold, returned } = await this.soldAndReturned(tx, businessId, body);
    if (body.creditSantim > 0 && sale.customerId === null) throw creditWithoutCustomer();
    if (paid(body.payments) + body.creditSantim !== body.totalSantim) {
      throw unprocessable('payments_mismatch', 'The money given back is not the total.', { expected: body.totalSantim - body.creditSantim });
    }
    if (sum(body.lines.map((l) => l.totalSantim)) !== body.totalSantim) {
      throw wrongMath('totalSantim', body.totalSantim, sum(body.lines.map((l) => l.totalSantim)));
    }
    if (sum(body.lines.map((l) => l.taxSantim)) !== body.taxSantim) {
      throw wrongMath('taxSantim', body.taxSantim, sum(body.lines.map((l) => l.taxSantim)));
    }
    for (const [i, l] of body.lines.entries()) {
      const line = sold.get(l.saleLineId)!;
      const before = returned.get(l.saleLineId)?.times ?? 0;
      for (const field of ['totalSantim', 'taxSantim'] as const) {
        if (!isReturnShare(l[field], line[field], line.quantityMilli, l.quantityMilli, before)) {
          throw wrongMath(`lines.${i}.${field}`, l[field], null);
        }
      }
    }
    const { counter, repeated } = await takeNumber(tx, businessId, body.number);

    const [made] = await tx
      .insert(saleReturns)
      .values({
        id: body.id,
        businessId,
        saleId: body.saleId,
        locationId: body.locationId,
        number: body.number,
        counter,
        numberRepeated: repeated,
        reason: body.reason,
        taxSantim: body.taxSantim,
        totalSantim: body.totalSantim,
        creditSantim: body.creditSantim,
        actorUserId: actor.userId,
        deviceId: actor.deviceId,
        occurredAt: body.occurredAt,
      })
      .returning();
    await tx.insert(saleReturnLines).values(body.lines.map((l) => ({ ...l, returnId: made.id, businessId })));
    await pay(tx, actor, body.payments, { returnId: made.id, locationId: body.locationId, occurredAt: body.occurredAt }, -1);

    const moved: { movement: StockMovement; balance: StockBalance }[] = [];
    const back = body.lines.filter((l) => l.restock).map((l) => ({ ...l, line: sold.get(l.saleLineId)! }));
    for (const { line, ...l } of back.sort((a, b) => inProductOrder(a.line, b.line))) {
      moved.push(
        await recordMovement(tx, actor, {
          id: l.id,
          locationId: body.locationId,
          productId: line.productId,
          kind: 'return',
          quantityMilli: toBaseMilli(l.quantityMilli, line.factorMilli),
          productUnitId: line.productUnitId,
          unitKey: line.unitKey,
          unitName: line.unitName,
          factorMilli: line.factorMilli,
          enteredMilli: l.quantityMilli,
          returnLineId: l.id,
          occurredAt: body.occurredAt,
        }),
      );
    }
    const owed = sale.customerId
      ? await recordEntry(tx, actor, {
          id: made.id,
          customerId: sale.customerId,
          locationId: made.locationId,
          kind: 'return',
          // Not -0, which JSON would keep apart from 0.
          amountSantim: made.creditSantim ? -made.creditSantim : 0,
          returnId: made.id,
          occurredAt: made.occurredAt,
        })
      : null;
    await audit(tx, actor, 'sale.return', 'sale_return', made.id, null, {
      number: made.number,
      numberRepeated: repeated,
      saleId: made.saleId,
      locationId: made.locationId,
      reason: made.reason,
      lines: body.lines.length,
      totalSantim: made.totalSantim,
      ...(owed && { customerId: sale.customerId, creditSantim: made.creditSantim }),
    });
    await appendFeed(tx, actor, [...moved.map((m) => balanceFeed(m.balance)), ...(owed ? [customerBalanceFeed(owed.balance)] : [])]);
    return { status: 201, body: await this.returnAnswer(tx, business, made) };
  }

  /** Sales at a location, newest first: everyone's with `reports.location`, else one's own. */
  list(business: BusinessRequest, query: ListSalesQuery) {
    const where = [eq(sales.businessId, business.ctx.businessId), eq(sales.locationId, query.locationId), ...this.mine(business, query.locationId)];
    if (query.from) where.push(gte(sales.occurredAt, query.from));
    if (query.to) where.push(lt(sales.occurredAt, query.to));
    if (query.number) where.push(like(sales.number, `%${query.number}%`));
    return this.db.inBusiness(business.ctx, async (tx) => {
      if (query.before) {
        const [cursor] = await tx
          .select({ occurredAt: sales.occurredAt, id: sales.id })
          .from(sales)
          .where(and(...where, eq(sales.id, query.before)));
        if (cursor) {
          where.push(or(lt(sales.occurredAt, cursor.occurredAt), and(eq(sales.occurredAt, cursor.occurredAt), lt(sales.id, cursor.id)))!);
        }
      }
      const rows = await tx
        .select({ sale: sales, actorName: users.name })
        .from(sales)
        .leftJoin(users, eq(users.id, sales.actorUserId))
        .where(and(...where))
        .orderBy(desc(sales.occurredAt), desc(sales.id))
        .limit(query.limit + 1);
      const page = rows.slice(0, query.limit);
      const back = await this.returnedTotals(tx, page.map((r) => r.sale.id));
      return {
        sales: page.map((r) => toSaleSummary(r.sale, r.actorName, back.get(r.sale.id) ?? 0)),
        next: rows.length > query.limit ? page[page.length - 1].sale.id : null,
      };
    });
  }

  /** A sale with its lines, payments and returns. One the person may not see is not found. */
  get(business: BusinessRequest, id: string) {
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [sale] = await tx
        .select()
        .from(sales)
        .where(and(eq(sales.businessId, business.ctx.businessId), eq(sales.id, id)));
      const seen =
        sale &&
        (can(business.access, 'reports.location', sale.locationId) ||
          can(business.access, 'sales.return', sale.locationId) ||
          (can(business.access, 'sales.create', sale.locationId) && sale.actorUserId === business.actor.userId));
      if (!seen) throw new AppError(HttpStatus.NOT_FOUND, 'sale_not_found', 'Sale not found.');
      return this.saleDetail(tx, sale);
    });
  }

  /** Narrows a list to one's own sales, unless the person sees everyone's there; 403 for neither. */
  private mine(business: BusinessRequest, locationId: string): SQL[] {
    if (can(business.access, 'reports.location', locationId)) return [];
    if (can(business.access, 'sales.create', locationId)) return [eq(sales.actorUserId, business.actor.userId)];
    throw new AppError(HttpStatus.FORBIDDEN, 'permission_denied', 'You do not have permission to do this.', {
      permission: 'sales.create',
      locationId,
    });
  }

  /** Why a return can't be recorded without the owner (§4.6, §4.7), or null. */
  async whyHeld(tx: Tx, business: BusinessRequest, body: CreateReturnBody) {
    const { businessId } = business.ctx;
    const [done] = await tx
      .select({ id: saleReturns.id })
      .from(saleReturns)
      .where(and(eq(saleReturns.businessId, businessId), eq(saleReturns.id, body.id)));
    if (done) return null;
    const [sale] = await tx
      .select({ id: sales.id })
      .from(sales)
      .where(and(eq(sales.businessId, businessId), eq(sales.id, body.saleId)));
    if (!sale) {
      const [held] = await tx
        .select({ id: quarantinedCommands.id })
        .from(quarantinedCommands)
        .where(
          and(eq(quarantinedCommands.businessId, businessId), eq(quarantinedCommands.entity, SALES), eq(quarantinedCommands.entityId, body.saleId)),
        );
      if (held) return { reason: 'sale_quarantined' as const, details: { saleId: body.saleId } };
      throw unprocessable('sale_not_found', 'The sale of this return was not found.');
    }
    const { sold, returned } = await this.soldAndReturned(tx, businessId, body);
    const over = body.lines.find((l) => (returned.get(l.saleLineId)?.quantityMilli ?? 0) + l.quantityMilli > sold.get(l.saleLineId)!.quantityMilli);
    return over ? { reason: 'return_exceeds_sale' as const, details: { saleId: body.saleId, saleLineId: over.saleLineId } } : null;
  }

  /** The sale's lines by id, and what was returned of each. One return of a sale at a time. */
  private async soldAndReturned(tx: Tx, businessId: string, body: CreateReturnBody) {
    await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`sale:${body.saleId}`}))`);
    const [sale] = await tx
      .select()
      .from(sales)
      .where(and(eq(sales.businessId, businessId), eq(sales.id, body.saleId)));
    if (!sale) throw unprocessable('sale_not_found', 'The sale of this return was not found.');
    if (sale.locationId !== body.locationId) throw unprocessable('location_mismatch', 'A return is made at the location of its sale.');
    const lines = await tx.select().from(saleLines).where(eq(saleLines.saleId, sale.id));
    const sold = new Map(lines.map((l) => [l.id, l]));
    const unknown = body.lines.find((l) => !sold.has(l.saleLineId));
    if (unknown) throw unprocessable('sale_line_not_found', 'A returned line is not in the sale.', { saleLineId: unknown.saleLineId });
    const rows = await tx
      .select({
        saleLineId: saleReturnLines.saleLineId,
        quantityMilli: sql<string>`sum(${saleReturnLines.quantityMilli})`,
        times: sql<string>`count(*)`,
      })
      .from(saleReturnLines)
      .where(inArray(saleReturnLines.saleLineId, [...sold.keys()]))
      .groupBy(saleReturnLines.saleLineId);
    const returned = new Map(rows.map((r) => [r.saleLineId, { quantityMilli: Number(r.quantityMilli), times: Number(r.times) }]));
    return { sale, sold, returned };
  }

  /** The location, price level, products and units are this business's (archived ones too, §4.1); answers today's prices by unit. */
  private async checkSaleReferences(tx: Tx, businessId: string, body: CreateSaleBody) {
    const [location] = await tx
      .select({ id: locations.id })
      .from(locations)
      .where(and(eq(locations.businessId, businessId), eq(locations.id, body.locationId)));
    if (!location) throw unprocessable('location_not_found', 'Location not found.');
    const [level] = await tx
      .select({ id: priceLevels.id })
      .from(priceLevels)
      .where(and(eq(priceLevels.businessId, businessId), eq(priceLevels.id, body.priceLevelId)));
    if (!level) throw unprocessable('price_level_not_found', 'Price level not found.');

    const productIds = [...new Set(body.lines.map((l) => l.productId))];
    const known = new Set(
      (
        await tx
          .select({ id: products.id })
          .from(products)
          .where(and(eq(products.businessId, businessId), inArray(products.id, productIds)))
      ).map((p) => p.id),
    );
    const missing = productIds.find((id) => !known.has(id));
    if (missing) throw unprocessable('product_not_found', 'A sold product was not found.', { productId: missing });

    const unitIds = [...new Set(body.lines.map((l) => l.productUnitId))];
    const units = new Map(
      (
        await tx
          .select()
          .from(productUnits)
          .where(and(eq(productUnits.businessId, businessId), inArray(productUnits.id, unitIds)))
      ).map((u) => [u.id, u]),
    );
    for (const line of body.lines) {
      const unit = units.get(line.productUnitId);
      if (!unit || unit.productId !== line.productId) {
        throw unprocessable('unit_not_found', 'A unit is not one of its product’s units.', { productId: line.productId });
      }
      assertFactor(unit, line);
    }

    const [business] = await tx.select({ byLocation: businesses.pricesPerLocation }).from(businesses).where(eq(businesses.id, businessId));
    const here = business.byLocation ? or(isNull(productPrices.locationId), eq(productPrices.locationId, body.locationId))! : isNull(productPrices.locationId);
    const rows = await tx
      .select()
      .from(productPrices)
      .where(
        and(
          eq(productPrices.businessId, businessId),
          eq(productPrices.priceLevelId, body.priceLevelId),
          inArray(productPrices.productUnitId, unitIds),
          here,
        ),
      );
    const prices = new Map<string, number>();
    // The location's own price replaces the business price (slice 3 spec §4.5).
    for (const p of rows.sort((a, b) => Number(a.locationId !== null) - Number(b.locationId !== null))) {
      if (p.priceSantim !== null) prices.set(p.productUnitId, p.priceSantim);
    }
    return { prices };
  }

  private async returnedTotals(tx: Tx, saleIds: string[]): Promise<Map<string, number>> {
    if (saleIds.length === 0) return new Map();
    const rows = await tx
      .select({ saleId: saleReturns.saleId, total: sql<string>`sum(${saleReturns.totalSantim})` })
      .from(saleReturns)
      .where(inArray(saleReturns.saleId, saleIds))
      .groupBy(saleReturns.saleId);
    return new Map(rows.map((r) => [r.saleId, Number(r.total)]));
  }

  private async saleDetail(tx: Tx, sale: Sale) {
    const [seller] = await tx.select({ name: users.name }).from(users).where(eq(users.id, sale.actorUserId));
    const lines = await tx.select().from(saleLines).where(eq(saleLines.saleId, sale.id)).orderBy(asc(saleLines.position));
    const taken = await tx.select().from(payments).where(eq(payments.saleId, sale.id)).orderBy(asc(payments.id));
    const returns = await tx.select().from(saleReturns).where(eq(saleReturns.saleId, sale.id)).orderBy(asc(saleReturns.createdAt), asc(saleReturns.id));
    const details = [];
    for (const r of returns) details.push(await this.returnDetail(tx, r));
    return {
      ...toSaleSummary(sale, seller?.name ?? null, sum(returns.map((r) => r.totalSantim))),
      lines: lines.map(toSaleLineResponse),
      payments: taken.map(toPaymentResponse),
      returns: details,
    };
  }

  private async returnDetail(tx: Tx, r: SaleReturn) {
    const [person] = await tx.select({ name: users.name }).from(users).where(eq(users.id, r.actorUserId));
    const lines = await tx.select().from(saleReturnLines).where(eq(saleReturnLines.returnId, r.id)).orderBy(asc(saleReturnLines.id));
    const refunds = await tx.select().from(payments).where(eq(payments.returnId, r.id)).orderBy(asc(payments.id));
    return toReturnResponse(r, person?.name ?? null, lines, refunds);
  }

  /** The sale as it is now, its movements, and the balances now: the same for a retry. */
  private async saleAnswer(tx: Tx, business: BusinessRequest, sale: Sale) {
    const detail = await this.saleDetail(tx, sale);
    const stock = await this.stockOf(tx, business, inArray(stockMovements.saleLineId, detail.lines.map((l) => l.id)));
    return { sale: detail, ...stock, customer: await customerAnswer(tx, sale.id) };
  }

  private async returnAnswer(tx: Tx, business: BusinessRequest, made: SaleReturn) {
    const detail = await this.returnDetail(tx, made);
    const stock = await this.stockOf(tx, business, inArray(stockMovements.returnLineId, detail.lines.map((l) => l.id)));
    return { return: detail, ...stock, customer: await customerAnswer(tx, made.id) };
  }

  private async stockOf(tx: Tx, business: BusinessRequest, which: SQL) {
    const moved = await tx.select().from(stockMovements).where(which).orderBy(asc(stockMovements.productId), asc(stockMovements.balanceVersion));
    const productIds = [...new Set(moved.map((m) => m.productId))];
    const balances = productIds.length
      ? await tx
          .select()
          .from(stockBalances)
          .where(and(eq(stockBalances.locationId, moved[0].locationId), inArray(stockBalances.productId, productIds)))
          .orderBy(asc(stockBalances.productId))
      : [];
    return { movements: moved.map((m) => toMovementResponse(m, business.access)), balances: balances.map(toBalanceResponse) };
  }
}

const creditWithoutCustomer = () => unprocessable('credit_without_customer', 'Only a customer can owe.');

/** Every amount is what the rules give (§4.2), and the payments and the credit cover the total exactly. */
function checkSaleMath(body: CreateSaleBody) {
  const right = saleAmounts(body);
  if (!right) throw wrongMath('discountSantim', body.discountSantim, null);
  for (const [i, line] of body.lines.entries()) {
    for (const field of ['amountSantim', 'discountSantim', 'taxSantim', 'totalSantim'] as const) {
      if (line[field] !== right.lines[i][field]) throw wrongMath(`lines.${i}.${field}`, line[field], right.lines[i][field]);
    }
  }
  if (body.taxSantim !== right.taxSantim) throw wrongMath('taxSantim', body.taxSantim, right.taxSantim);
  if (body.totalSantim !== right.totalSantim) throw wrongMath('totalSantim', body.totalSantim, right.totalSantim);
  if (body.creditSantim > 0 && !body.customerId) throw creditWithoutCustomer();
  if (paid(body.payments) + body.creditSantim !== body.totalSantim) {
    throw unprocessable('payments_mismatch', 'The payments are not the total.', { expected: body.totalSantim - body.creditSantim });
  }
}
