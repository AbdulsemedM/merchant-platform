/**
 * The customer ledger's core (slice 6 spec §4.2), shared by everything that
 * changes a debt: sales, returns, money received and corrections.
 */
import { and, eq, sql } from 'drizzle-orm';
import type { Actor } from '../business/audit.js';
import {
  type Customer,
  type CustomerBalance,
  customerBalances,
  customerEntries,
  type CustomerEntry,
  customerPayments,
  customers,
} from '../database/schema.js';
import type { Tx } from '../database/tenant-db.js';
import { unprocessable } from '../stock/ledger.js';
import type { FeedEntry } from '../sync/write.js';

/** Feed entity names, as phones pull them (`/sync/<entity>/changes`). */
export const CUSTOMERS = 'customers';
export const CUSTOMER_BALANCES = 'customer-balances';

export const toBalanceResponse = (b: CustomerBalance) => ({
  /** The customer's id: one balance each. */
  id: b.customerId,
  balanceSantim: b.balanceSantim,
  version: b.version,
  lastPaidAt: b.lastPaidAt?.toISOString() ?? null,
});

export const toEntryResponse = (e: CustomerEntry) => ({
  id: e.id,
  customerId: e.customerId,
  locationId: e.locationId,
  kind: e.kind,
  reason: e.reason,
  amountSantim: e.amountSantim,
  saleId: e.saleId,
  returnId: e.returnId,
  paymentId: e.paymentId,
  note: e.note,
  balanceVersion: e.balanceVersion,
  occurredAt: e.occurredAt.toISOString(),
  createdAt: e.createdAt.toISOString(),
});

/** Business-wide: phones get it by permission, not by location (§5). */
export const customerFeed = (entity: string, entityId: string, data: unknown, version: number): FeedEntry => ({
  entity,
  entityId,
  op: 'upsert',
  data,
  version,
  locationId: null,
});

/** The customer, if they are this business's (archived too, §4.1). */
export async function requireCustomer(tx: Tx, businessId: string, customerId: string): Promise<Customer> {
  const [customer] = await tx
    .select()
    .from(customers)
    .where(and(eq(customers.businessId, businessId), eq(customers.id, customerId)));
  if (!customer) throw unprocessable('customer_not_found', 'Customer not found.', { customerId });
  return customer;
}

/** One writer at a time per customer. Taken after a command's other locks, so two never wait in a circle (§4.6). */
export async function lockCustomer(tx: Tx, customerId: string) {
  await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`customer:${customerId}`}))`);
}

type NewEntry = Omit<typeof customerEntries.$inferInsert, 'businessId' | 'balanceSantim' | 'balanceVersion' | 'actorUserId' | 'deviceId'>;

/** Adds one entry and changes the balance with it. */
export async function recordEntry(tx: Tx, actor: Actor, values: NewEntry): Promise<{ entry: CustomerEntry; balance: CustomerBalance }> {
  await lockCustomer(tx, values.customerId);
  const paidAt = values.kind === 'payment' ? values.occurredAt : null;
  const [balance] = await tx
    .insert(customerBalances)
    .values({ customerId: values.customerId, businessId: actor.businessId, balanceSantim: values.amountSantim, version: 1, lastPaidAt: paidAt })
    .onConflictDoUpdate({
      target: customerBalances.customerId,
      set: {
        balanceSantim: sql`${customerBalances.balanceSantim} + excluded.balance_santim`,
        version: sql`${customerBalances.version} + 1`,
        // greatest() ignores nulls.
        lastPaidAt: sql`greatest(${customerBalances.lastPaidAt}, excluded.last_paid_at)`,
        updatedAt: new Date(),
      },
    })
    .returning();
  const [entry] = await tx
    .insert(customerEntries)
    .values({
      ...values,
      businessId: actor.businessId,
      balanceSantim: balance.balanceSantim,
      balanceVersion: balance.version,
      actorUserId: actor.userId,
      deviceId: actor.deviceId,
    })
    .returning();
  if (values.kind !== 'payment_cancelled') return { entry, balance };

  // The latest payment that still stands (§6).
  const [corrected] = await tx
    .update(customerBalances)
    .set({
      lastPaidAt: sql`(select max(${customerPayments.occurredAt}) from ${customerPayments}
        where ${customerPayments.customerId} = ${values.customerId} and not exists (
          select 1 from ${customerEntries} where ${customerEntries.paymentId} = ${customerPayments.id} and ${customerEntries.kind} = 'payment_cancelled'))`,
    })
    .where(eq(customerBalances.customerId, values.customerId))
    .returning();
  return { entry, balance: corrected };
}

export const balanceFeed = (balance: CustomerBalance) =>
  customerFeed(CUSTOMER_BALANCES, balance.customerId, toBalanceResponse(balance), balance.version);

/** What a phone needs to settle its own entry: the version it produced, and the balance now (§8). Null when it has none. */
export async function customerAnswer(tx: Tx, entryId: string) {
  const [row] = await tx
    .select({ entry: customerEntries, balance: customerBalances })
    .from(customerEntries)
    .innerJoin(customerBalances, eq(customerBalances.customerId, customerEntries.customerId))
    .where(eq(customerEntries.id, entryId));
  return row ? { entry: toEntryResponse(row.entry), balance: toBalanceResponse(row.balance) } : null;
}
