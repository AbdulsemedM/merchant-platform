import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { sql } from 'drizzle-orm';
import type { Database } from './database.js';

/** A transaction handle. Use it for every query inside the callback. */
export type Tx = Parameters<Parameters<Database['transaction']>[0]>[0];

export interface UserContext {
  userId: string;
  email: string;
}

export interface BusinessContext extends UserContext {
  businessId: string;
}

/**
 * The only way services reach the database (ADR 0003).
 *
 * Each call runs in its own transaction, switched to the `app_user` role so
 * row-level security applies, with `app.*` settings scoped to the transaction.
 * The injected Drizzle client connects as the owner role and bypasses RLS, so
 * nothing outside this class should use it (health checks excepted).
 */
@Injectable()
export class TenantDb {
  constructor(@InjectDrizzle() private readonly db: Database) {}

  /** Tenant tables show only `ctx.businessId`'s rows; writes to another business fail. */
  inBusiness<T>(ctx: BusinessContext, fn: (tx: Tx) => Promise<T>): Promise<T> {
    return this.run({ business_id: ctx.businessId, user_id: ctx.userId, user_email: ctx.email }, fn);
  }

  /** No business selected: only the user's own memberships, invitations and their businesses are visible. */
  asUser<T>(ctx: UserContext, fn: (tx: Tx) => Promise<T>): Promise<T> {
    return this.run({ user_id: ctx.userId, user_email: ctx.email }, fn);
  }

  /** Before sign-in: global identity tables only; every tenant table is empty. */
  anonymous<T>(fn: (tx: Tx) => Promise<T>): Promise<T> {
    return this.run({}, fn);
  }

  private run<T>(settings: Partial<Record<'business_id' | 'user_id' | 'user_email', string>>, fn: (tx: Tx) => Promise<T>) {
    return this.db.transaction(async (tx) => {
      await tx.execute(sql`select
        set_config('app.business_id', ${settings.business_id ?? ''}, true),
        set_config('app.user_id', ${settings.user_id ?? ''}, true),
        set_config('app.user_email', ${settings.user_email ?? ''}, true)`);
      await tx.execute(sql`set local role app_user`);
      return fn(tx);
    });
  }
}
