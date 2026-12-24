import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, eq, gte, inArray, lt, or, sql } from 'drizzle-orm';
import { v7 as uuid } from 'uuid';
import { can, canSeeCustomers } from '../access/permissions.js';
import { normalizePhone } from '../auth/identifier.js';
import { audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { answer, checkBaseVersion } from '../catalog/master-data.js';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation } from '../database/errors.js';
import {
  type Customer,
  customerEntries,
  type CustomerPayment,
  customerPayments,
  customers,
  locations,
  payments,
  saleReturns,
  sales,
  users,
} from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { paid, pay, takeNumber, toPaymentResponse } from '../sales/payments.js';
import { unprocessable } from '../stock/ledger.js';
import { appendFeed, command, idempotent, type WriteRequest, type WriteResult } from '../sync/write.js';
import type {
  CancelPaymentBody,
  CreateCustomerBody,
  CreateCustomerEntryBody,
  CreateCustomerPaymentBody,
  ListEntriesQuery,
  UpdateCustomerBody,
} from './customers.schemas.js';
import { balanceFeed, customerAnswer, customerFeed, CUSTOMERS, lockCustomer, recordEntry, requireCustomer, toEntryResponse } from './ledger.js';

/** Command entities, as quarantine stores them. */
export const CUSTOMER_PAYMENTS = 'customer-payments';
export const CUSTOMER_ENTRIES = 'customer-entries';

export const toCustomerResponse = (c: Customer) => ({
  id: c.id,
  name: c.name,
  phone: c.phone,
  note: c.note,
  creditLimitSantim: c.creditLimitSantim,
  archived: c.archivedAt !== null,
  version: c.version,
});

/** A foreign or landline number is kept as it was typed (§4.1). */
const phoneOf = (typed: string | null) => (typed === null ? null : (normalizePhone(typed) ?? typed));

/**
 * Customers and what they owe (slice 6 spec). A debt is never set: it's the
 * sum of entries, each made by a sale, a return, money received or a
 * correction.
 */
@Injectable()
export class CustomersService {
  constructor(private readonly db: TenantDb) {}

  // ---- The directory ----

  /**
   * Adds a customer. Never refused for a permission, even to someone
   * deactivated since: the sale that waits for this customer would be refused
   * with it, and a sale already made would be lost (§4.1).
   */
  async create(business: BusinessRequest, body: CreateCustomerBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    try {
      return await this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
        const [existing] = await tx
          .select()
          .from(customers)
          .where(and(eq(customers.businessId, businessId), eq(customers.id, body.id)));
        if (existing) return answer(200, toCustomerResponse(existing), existing.version);
        const [row] = await tx
          .insert(customers)
          .values({
            id: body.id,
            businessId,
            name: body.name,
            phone: phoneOf(body.phone ?? null),
            note: body.note ?? null,
            createdBy: business.actor.userId,
          })
          .returning();
        const response = toCustomerResponse(row);
        await audit(tx, business.actor, 'customer.create', 'customer', row.id, null, response);
        await appendFeed(tx, business.actor, [customerFeed(CUSTOMERS, row.id, response, row.version)]);
        return answer(201, response, row.version);
      }));
    } catch (error) {
      throw isUniqueViolation(error) ? unprocessable('id_conflict', 'Use a new id.') : error;
    }
  }

  /** Changes only the details sent. A stale base version is a 412 the phone settles detail by detail (§3.7). */
  update(business: BusinessRequest, customerId: string, body: UpdateCustomerBody, write: WriteRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, (tx) => idempotent(tx, business.actor, write, async () => {
      const where = and(eq(customers.businessId, businessId), eq(customers.id, customerId));
      const [before] = await tx.select().from(customers).where(where).for('update');
      if (!before) throw new AppError(HttpStatus.NOT_FOUND, 'customer_not_found', 'Customer not found.');
      checkBaseVersion(write.baseVersion, before.version, toCustomerResponse(before));
      const [after] = await tx
        .update(customers)
        .set({
          name: body.name,
          phone: body.phone === undefined ? undefined : phoneOf(body.phone),
          note: body.note,
          creditLimitSantim: body.creditLimitSantim,
          archivedAt: body.archived === undefined ? undefined : body.archived ? (before.archivedAt ?? new Date()) : null,
          updatedAt: new Date(),
          version: sql`${customers.version} + 1`,
        })
        .where(where)
        .returning();
      const response = toCustomerResponse(after);
      await audit(tx, business.actor, 'customer.update', 'customer', after.id, toCustomerResponse(before), response);
      await appendFeed(tx, business.actor, [customerFeed(CUSTOMERS, after.id, response, after.version)]);
      return answer(200, response, after.version);
    }));
  }

  // ---- Money received ----

  /** 201, 200 for a payment already recorded, or 202 quarantined. */
  receive(business: BusinessRequest, body: CreateCustomerPaymentBody, write: WriteRequest) {
    const spec = {
      entity: CUSTOMER_PAYMENTS,
      entityId: body.id,
      permission: 'payments.customer_collect' as const,
      locationId: body.locationId,
      body,
      occurredAt: body.occurredAt,
    };
    return this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () => command(tx, business, spec, () => this.applyPayment(tx, business, body))),
    );
  }

  /**
   * Records money received, more than the debt too: it was handed over
   * (§3.3). Permissions are the caller's to check.
   */
  async applyPayment(tx: Tx, business: BusinessRequest, body: CreateCustomerPaymentBody): Promise<WriteResult> {
    const { businessId } = business.ctx;
    const { actor } = business;
    const [existing] = await tx
      .select()
      .from(customerPayments)
      .where(and(eq(customerPayments.businessId, businessId), eq(customerPayments.id, body.id)));
    if (existing) return { status: 200, body: await this.paymentAnswer(tx, existing) };

    if (paid(body.payments) !== body.totalSantim) {
      throw unprocessable('payments_mismatch', 'The payments are not the total.', { expected: body.totalSantim });
    }
    await requireCustomer(tx, businessId, body.customerId);
    await requireLocation(tx, businessId, body.locationId);
    const { counter, repeated } = await takeNumber(tx, businessId, body.number);
    const [made] = await tx
      .insert(customerPayments)
      .values({
        id: body.id,
        businessId,
        customerId: body.customerId,
        locationId: body.locationId,
        number: body.number,
        counter,
        numberRepeated: repeated,
        totalSantim: body.totalSantim,
        note: body.note ?? null,
        actorUserId: actor.userId,
        deviceId: actor.deviceId,
        occurredAt: body.occurredAt,
      })
      .returning();
    await pay(tx, actor, body.payments, { customerPaymentId: made.id, locationId: made.locationId, occurredAt: made.occurredAt }, 1);
    const { balance } = await recordEntry(tx, actor, {
      id: made.id,
      customerId: made.customerId,
      locationId: made.locationId,
      kind: 'payment',
      amountSantim: -made.totalSantim,
      paymentId: made.id,
      note: made.note,
      occurredAt: made.occurredAt,
    });
    await audit(tx, actor, 'customer_payment.create', 'customer_payment', made.id, null, {
      number: made.number,
      numberRepeated: repeated,
      customerId: made.customerId,
      locationId: made.locationId,
      totalSantim: made.totalSantim,
    });
    await appendFeed(tx, actor, [balanceFeed(balance)]);
    return { status: 201, body: await this.paymentAnswer(tx, made) };
  }

  /** Gives a payment recorded by mistake back, once, and restores the debt (§4.4). */
  cancelPayment(business: BusinessRequest, paymentId: string, body: CancelPaymentBody) {
    const { businessId } = business.ctx;
    const { actor } = business;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [payment] = await tx
        .select()
        .from(customerPayments)
        .where(and(eq(customerPayments.businessId, businessId), eq(customerPayments.id, paymentId)));
      if (!payment) throw new AppError(HttpStatus.NOT_FOUND, 'payment_not_found', 'Payment not found.');
      if (!can(business.access, 'customers.manage', payment.locationId)) {
        throw denied('customers.manage', payment.locationId);
      }
      await lockCustomer(tx, payment.customerId);
      const [done] = await tx
        .select({ id: customerEntries.id })
        .from(customerEntries)
        .where(and(eq(customerEntries.paymentId, payment.id), eq(customerEntries.kind, 'payment_cancelled')));
      if (done) throw unprocessable('already_cancelled', 'This payment was already cancelled.');

      const now = new Date();
      const taken = await tx.select().from(payments).where(eq(payments.customerPaymentId, payment.id));
      await pay(
        tx,
        actor,
        taken.map((p) => ({ id: uuid(), method: p.method, amountSantim: p.amountSantim, reference: p.reference })),
        { customerPaymentId: payment.id, locationId: payment.locationId, occurredAt: now },
        -1,
      );
      const { entry, balance } = await recordEntry(tx, actor, {
        id: uuid(),
        customerId: payment.customerId,
        locationId: payment.locationId,
        kind: 'payment_cancelled',
        amountSantim: payment.totalSantim,
        paymentId: payment.id,
        note: body.reason,
        occurredAt: now,
      });
      await audit(tx, actor, 'customer_payment.cancel', 'customer_payment', payment.id, null, {
        number: payment.number,
        customerId: payment.customerId,
        totalSantim: payment.totalSantim,
        reason: body.reason,
      });
      await appendFeed(tx, actor, [balanceFeed(balance)]);
      return { customer: (await customerAnswer(tx, entry.id))! };
    });
  }

  // ---- Old debts and corrections ----

  /** 201, 200 for an entry already recorded, or 202 quarantined. */
  correct(business: BusinessRequest, body: CreateCustomerEntryBody, write: WriteRequest) {
    const spec = {
      entity: CUSTOMER_ENTRIES,
      entityId: body.id,
      permission: 'customers.manage' as const,
      locationId: body.locationId,
      body,
      occurredAt: body.occurredAt,
    };
    return this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () => command(tx, business, spec, () => this.applyEntry(tx, business, body))),
    );
  }

  /** Records an old debt, once per customer, or a correction. Permissions are the caller's to check. */
  async applyEntry(tx: Tx, business: BusinessRequest, body: CreateCustomerEntryBody): Promise<WriteResult> {
    const { businessId } = business.ctx;
    const { actor } = business;
    const existing = await customerAnswer(tx, body.id);
    if (existing) return { status: 200, body: { customer: existing } };

    await requireCustomer(tx, businessId, body.customerId);
    await requireLocation(tx, businessId, body.locationId);
    await lockCustomer(tx, body.customerId);
    if (body.kind === 'opening') {
      const [opening] = await tx
        .select({ id: customerEntries.id })
        .from(customerEntries)
        .where(and(eq(customerEntries.customerId, body.customerId), eq(customerEntries.kind, 'opening')));
      if (opening) throw unprocessable('opening_exists', 'What this customer already owed was entered before. Use a correction.');
    }
    const { entry, balance } = await recordEntry(tx, actor, {
      id: body.id,
      customerId: body.customerId,
      locationId: body.locationId,
      kind: body.kind,
      reason: body.kind === 'correction' ? body.reason : null,
      amountSantim: body.amountSantim,
      note: body.note ?? null,
      occurredAt: body.occurredAt,
    });
    await audit(tx, actor, `customer.${body.kind}`, 'customer', body.customerId, null, {
      entryId: entry.id,
      locationId: entry.locationId,
      reason: entry.reason,
      amountSantim: entry.amountSantim,
      note: entry.note,
    });
    await appendFeed(tx, actor, [balanceFeed(balance)]);
    return { status: 201, body: { customer: await customerAnswer(tx, entry.id) } };
  }

  // ---- History ----

  /**
   * A customer's entries, newest first by when they were made. A sale made
   * offline can arrive after later ones, so what they owed after each entry
   * is added up in this order, not taken from the order of arrival.
   */
  entries(business: BusinessRequest, customerId: string, query: ListEntriesQuery) {
    if (!canSeeCustomers(business.access)) throw denied('payments.customer_collect');
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [customer] = await tx
        .select({ id: customers.id })
        .from(customers)
        .where(and(eq(customers.businessId, businessId), eq(customers.id, customerId)));
      if (!customer) throw new AppError(HttpStatus.NOT_FOUND, 'customer_not_found', 'Customer not found.');
      const theirs = and(eq(customerEntries.businessId, businessId), eq(customerEntries.customerId, customerId))!;

      const running = tx.$with('running').as(
        tx
          .select({
            id: customerEntries.id,
            occurredAt: customerEntries.occurredAt,
            balanceVersion: customerEntries.balanceVersion,
            runningSantim:
              sql<string>`sum(${customerEntries.amountSantim}) over (order by ${customerEntries.occurredAt}, ${customerEntries.balanceVersion})`.as('running_santim'),
          })
          .from(customerEntries)
          .where(theirs),
      );
      const where = [];
      if (query.from) where.push(gte(running.occurredAt, query.from));
      if (query.to) where.push(lt(running.occurredAt, query.to));
      if (query.before) {
        const [cursor] = await tx.select().from(customerEntries).where(and(theirs, eq(customerEntries.id, query.before)));
        if (!cursor) throw new AppError(HttpStatus.NOT_FOUND, 'entry_not_found', 'Entry not found.');
        where.push(
          or(
            lt(running.occurredAt, cursor.occurredAt),
            and(eq(running.occurredAt, cursor.occurredAt), lt(running.balanceVersion, cursor.balanceVersion)),
          )!,
        );
      }
      const rows = await tx
        .with(running)
        .select({
          entry: customerEntries,
          runningSantim: running.runningSantim,
          actorName: users.name,
          sale: { number: sales.number, totalSantim: sales.totalSantim },
          back: { number: saleReturns.number, totalSantim: saleReturns.totalSantim },
          payment: { number: customerPayments.number, totalSantim: customerPayments.totalSantim },
        })
        .from(running)
        .innerJoin(customerEntries, eq(customerEntries.id, running.id))
        .leftJoin(users, eq(users.id, customerEntries.actorUserId))
        .leftJoin(sales, eq(sales.id, customerEntries.saleId))
        .leftJoin(saleReturns, eq(saleReturns.id, customerEntries.returnId))
        .leftJoin(customerPayments, eq(customerPayments.id, customerEntries.paymentId))
        .where(and(...where))
        .orderBy(sql`${running.occurredAt} desc, ${running.balanceVersion} desc`)
        .limit(query.limit + 1);
      const page = rows.slice(0, query.limit);

      const paymentIds = [...new Set(page.flatMap((r) => r.entry.paymentId ?? []))];
      const cancelled = new Set<string | null>();
      const methods: (typeof payments.$inferSelect)[] = [];
      if (paymentIds.length > 0) {
        const gone = await tx
          .select({ paymentId: customerEntries.paymentId })
          .from(customerEntries)
          .where(and(inArray(customerEntries.paymentId, paymentIds), eq(customerEntries.kind, 'payment_cancelled')));
        for (const g of gone) cancelled.add(g.paymentId);
        methods.push(...(await tx.select().from(payments).where(inArray(payments.customerPaymentId, paymentIds)).orderBy(asc(payments.id))));
      }
      let startSantim = 0;
      if (query.from) {
        const [{ start }] = await tx
          .select({ start: sql<string>`coalesce(sum(${customerEntries.amountSantim}), 0)` })
          .from(customerEntries)
          .where(and(theirs, lt(customerEntries.occurredAt, query.from)));
        startSantim = Number(start);
      }
      return {
        entries: page.map(({ entry, runningSantim, actorName, sale, back, payment }) => {
          const of = sale ?? back ?? payment;
          const givenBack = entry.kind === 'payment_cancelled';
          return {
            ...toEntryResponse(entry),
            balanceSantim: Number(runningSantim),
            number: of?.number ?? null,
            totalSantim: of?.totalSantim ?? null,
            actorName,
            cancelled: entry.kind === 'payment' && cancelled.has(entry.paymentId),
            payments: methods.filter((m) => m.customerPaymentId === entry.paymentId && m.amountSantim < 0 === givenBack).map(toPaymentResponse),
          };
        }),
        startSantim,
        next: rows.length > query.limit ? page[page.length - 1].entry.id : null,
      };
    });
  }

  private async paymentAnswer(tx: Tx, made: CustomerPayment) {
    const methods = await tx
      .select()
      .from(payments)
      .where(and(eq(payments.customerPaymentId, made.id), sql`${payments.amountSantim} > 0`))
      .orderBy(asc(payments.id));
    return {
      payment: {
        id: made.id,
        customerId: made.customerId,
        locationId: made.locationId,
        number: made.number,
        numberRepeated: made.numberRepeated,
        totalSantim: made.totalSantim,
        note: made.note,
        payments: methods.map(toPaymentResponse),
        occurredAt: made.occurredAt.toISOString(),
        createdAt: made.createdAt.toISOString(),
      },
      customer: await customerAnswer(tx, made.id),
    };
  }
}

const denied = (permission: string, locationId?: string) =>
  new AppError(HttpStatus.FORBIDDEN, 'permission_denied', 'You do not have permission to do this.', { permission, locationId });

async function requireLocation(tx: Tx, businessId: string, locationId: string) {
  const [location] = await tx
    .select({ id: locations.id })
    .from(locations)
    .where(and(eq(locations.businessId, businessId), eq(locations.id, locationId)));
  if (!location) throw unprocessable('location_not_found', 'Location not found.');
}
