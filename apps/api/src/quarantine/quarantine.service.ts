import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, count, eq, isNull, sql } from 'drizzle-orm';
import type { z } from 'zod';
import { audit } from '../business/audit.js';
import type { BusinessRequest } from '../business/business-access.js';
import { AppError } from '../common/app-error.js';
import { createCustomerEntrySchema, createCustomerPaymentSchema } from '../customers/customers.schemas.js';
import { CUSTOMER_ENTRIES, CUSTOMER_PAYMENTS, CustomersService } from '../customers/customers.service.js';
import { businessDevices, quarantinedCommands, users } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import { createReturnSchema, createSaleSchema } from '../sales/sales.schemas.js';
import { SALE_RETURNS, SALES, SalesService } from '../sales/sales.service.js';
import { unprocessable } from '../stock/ledger.js';
import { createCountSchema, createMovementSchema } from '../stock/stock.schemas.js';
import { STOCK_COUNTS, STOCK_MOVEMENTS, StockService } from '../stock/stock.service.js';
import type { ReviewBody } from './quarantine.schemas.js';

type Held = typeof quarantinedCommands.$inferSelect;

const PAGE = 100;

/**
 * The owner's review of commands held back because their actor had lost the
 * permission (slice 5 spec §3.6, §4.7). Accepting applies the command with
 * its original person, phone and time; dismissing records only the review.
 */
@Injectable()
export class QuarantineService {
  constructor(
    private readonly db: TenantDb,
    private readonly sales: SalesService,
    private readonly stock: StockService,
    private readonly customers: CustomersService,
  ) {}

  /** What waits for review, oldest first. */
  list(business: BusinessRequest) {
    const open = and(eq(quarantinedCommands.businessId, business.ctx.businessId), isNull(quarantinedCommands.reviewedAt));
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [{ total }] = await tx.select({ total: count() }).from(quarantinedCommands).where(open);
      const rows = await tx
        .select({ held: quarantinedCommands, actorName: users.name, deviceCode: businessDevices.code })
        .from(quarantinedCommands)
        .leftJoin(users, eq(users.id, quarantinedCommands.actorUserId))
        .leftJoin(
          businessDevices,
          and(eq(businessDevices.businessId, quarantinedCommands.businessId), eq(businessDevices.deviceId, quarantinedCommands.deviceId)),
        )
        .where(open)
        .orderBy(asc(quarantinedCommands.receivedAt), asc(quarantinedCommands.id))
        .limit(PAGE);
      return {
        commands: rows.map(({ held, actorName, deviceCode }) => ({
          id: held.id,
          entity: held.entity,
          entityId: held.entityId,
          body: held.body,
          reason: held.reason,
          details: held.details,
          actorUserId: held.actorUserId,
          actorName,
          deviceCode,
          occurredAt: held.occurredAt?.toISOString() ?? null,
          receivedAt: held.receivedAt.toISOString(),
        })),
        total,
      };
    });
  }

  /** Accepts or dismisses a held command, once. A refusal leaves it waiting. */
  review(business: BusinessRequest, id: string, body: ReviewBody) {
    return this.db.inBusiness(business.ctx, async (tx) => {
      const [held] = await tx
        .select()
        .from(quarantinedCommands)
        .where(and(eq(quarantinedCommands.businessId, business.ctx.businessId), eq(quarantinedCommands.id, id)))
        .for('update');
      if (!held) throw new AppError(HttpStatus.NOT_FOUND, 'quarantined_command_not_found', 'Nothing with this id was held back.');
      if (held.reviewedAt) {
        throw unprocessable('already_reviewed', 'This was already reviewed.', { decision: held.decision });
      }
      // Locked before anything is applied, so two reviews never wait for each other in a circle.
      const returns = held.entity === SALES ? await this.openReturns(tx, business, held.entityId) : [];

      const alsoReviewed: string[] = [];
      if (body.decision === 'accept') {
        await this.apply(tx, business, held);
        for (const r of returns) {
          if (r.reason === 'sale_quarantined' && (await this.applyWithSale(tx, business, r))) alsoReviewed.push(r.id);
        }
      } else {
        // The return of a sale that isn't recorded can't be recorded either.
        alsoReviewed.push(...returns.map((r) => r.id));
      }
      for (const row of [held, ...returns.filter((r) => alsoReviewed.includes(r.id))]) await this.close(tx, business, row, body);
      return { id: held.id, decision: body.decision, alsoReviewed };
    });
  }

  /** The returns of a held sale that wait too, oldest first. */
  private openReturns(tx: Tx, business: BusinessRequest, saleId: string) {
    return tx
      .select()
      .from(quarantinedCommands)
      .where(
        and(
          eq(quarantinedCommands.businessId, business.ctx.businessId),
          eq(quarantinedCommands.entity, SALE_RETURNS),
          sql`${quarantinedCommands.body} ->> 'saleId' = ${saleId}`,
          isNull(quarantinedCommands.reviewedAt),
        ),
      )
      .orderBy(asc(quarantinedCommands.receivedAt), asc(quarantinedCommands.id))
      .for('update');
  }

  /** Records a held command as it was made, by the person and phone that made it. */
  private async apply(tx: Tx, business: BusinessRequest, held: Held) {
    const as = madeBy(business, held);
    switch (held.entity) {
      case SALES:
        return this.sales.applySale(tx, as, parse(createSaleSchema, held));
      case SALE_RETURNS:
        return this.sales.applyReturn(tx, as, parse(createReturnSchema, held));
      case STOCK_MOVEMENTS:
        return this.stock.applyMovement(tx, as, parse(createMovementSchema, held));
      case STOCK_COUNTS:
        return this.stock.applyCount(tx, as, parse(createCountSchema, held));
      case CUSTOMER_PAYMENTS:
        return this.customers.applyPayment(tx, as, parse(createCustomerPaymentSchema, held));
      case CUSTOMER_ENTRIES:
        return this.customers.applyEntry(tx, as, parse(createCustomerEntrySchema, held));
      default:
        throw unprocessable('command_unknown', 'This can only be dismissed.', { entity: held.entity });
    }
  }

  /**
   * Records a return that waited only for its sale. One that gives back more
   * than was sold, or can't be recorded, keeps waiting for its own review and
   * doesn't stop the sale. Answers whether it was recorded.
   */
  private async applyWithSale(tx: Tx, business: BusinessRequest, held: Held): Promise<boolean> {
    try {
      return await tx.transaction(async (savepoint) => {
        const why = await this.sales.whyHeld(savepoint, madeBy(business, held), parse(createReturnSchema, held));
        if (why) {
          await savepoint
            .update(quarantinedCommands)
            .set({ reason: why.reason, details: { ...why.details, locationId: (held.details as { locationId?: string } | null)?.locationId ?? null } })
            .where(eq(quarantinedCommands.id, held.id));
          return false;
        }
        await this.apply(savepoint, business, held);
        return true;
      });
    } catch (error) {
      if (error instanceof AppError) return false;
      throw error;
    }
  }

  private async close(tx: Tx, business: BusinessRequest, held: Held, body: ReviewBody) {
    const note = body.note ?? null;
    await tx
      .update(quarantinedCommands)
      .set({ reviewedAt: sql`now()`, reviewedBy: business.actor.userId, decision: body.decision, reviewNote: note })
      .where(eq(quarantinedCommands.id, held.id));
    await audit(tx, business.actor, `quarantine.${body.decision}`, 'quarantined_command', held.id, null, {
      entity: held.entity,
      entityId: held.entityId,
      actorUserId: held.actorUserId,
      reason: held.reason,
      note,
    });
  }
}

const madeBy = (business: BusinessRequest, held: Held): BusinessRequest => ({
  ...business,
  actor: { businessId: held.businessId, userId: held.actorUserId, deviceId: held.deviceId },
});

/** A held command as its endpoint would read it. One from before a rule changed can only be dismissed. */
function parse<S extends z.ZodType>(schema: S, held: Held): z.output<S> {
  const parsed = schema.safeParse(held.body);
  if (!parsed.success) throw unprocessable('command_invalid', 'This can no longer be recorded.', { issues: parsed.error.issues.map((i) => i.message) });
  return parsed.data;
}
