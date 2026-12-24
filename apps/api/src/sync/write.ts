/**
 * What every write that comes through sync shares (slice 2 spec §4): the
 * idempotency key, the base version, the change feed and quarantine. Each
 * helper takes the write's own transaction, so the record, its audit row, its
 * feed rows and its stored answer commit together (spec §4.5).
 */
import { createHash } from 'node:crypto';
import { createParamDecorator, type ExecutionContext, HttpStatus } from '@nestjs/common';
import { and, eq, sql } from 'drizzle-orm';
import type { Response } from 'express';
import { v7 as uuid } from 'uuid';
import { can, type Permission } from '../access/permissions.js';
import type { BusinessRequest } from '../business/business-access.js';
import type { Actor } from '../business/audit.js';
import { AppError } from '../common/app-error.js';
import { businesses, changeFeed, idempotencyKeys, quarantinedCommands } from '../database/schema.js';
import type { Tx } from '../database/tenant-db.js';

/** What a write request carries besides its body. */
export interface WriteRequest {
  /** From `Idempotency-Key`; absent for writes not made through sync. */
  idempotencyKey?: string;
  /** From `If-Match`: the version the change was made against. */
  baseVersion?: number;
  /** SHA-256 of the method, path, base version and body. */
  hash: Buffer;
}

/** A write's answer, stored with its idempotency key and replayed as is. */
export interface WriteResult<T = unknown> {
  status: number;
  body: T;
  headers?: Record<string, string>;
}

const KEY = /^[\x21-\x7e]{1,255}$/;

/** Reads `Idempotency-Key` and `If-Match`, and fingerprints the request. */
export const Write = createParamDecorator((_: unknown, context: ExecutionContext): WriteRequest => {
  const req = context.switchToHttp().getRequest<{ method: string; path: string; body: unknown; headers: Record<string, string | undefined> }>();
  const key = req.headers['idempotency-key'];
  if (key !== undefined && !KEY.test(key)) {
    throw new AppError(HttpStatus.BAD_REQUEST, 'invalid_idempotency_key', 'Idempotency-Key must be 1 to 255 visible ASCII characters.');
  }
  const baseVersion = parseIfMatch(req.headers['if-match']);
  const hash = createHash('sha256')
    .update(`${req.method} ${req.path}\n${baseVersion ?? ''}\n${canonicalJson(req.body ?? null)}`)
    .digest();
  return { idempotencyKey: key, baseVersion, hash };
});

/** `"3"`, `W/"3"` or `3` → 3. Anything else is a 400: a version we can't read must not be ignored. */
export function parseIfMatch(value: string | undefined): number | undefined {
  if (value === undefined) return undefined;
  const match = /^(?:W\/)?"?(\d{1,9})"?$/.exec(value.trim());
  if (!match) throw new AppError(HttpStatus.BAD_REQUEST, 'invalid_if_match', 'If-Match must be a version number.');
  return Number(match[1]);
}

export const etag = (version: number) => `"${version}"`;

/** JSON with object keys sorted, so the same body always hashes the same. */
export function canonicalJson(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(canonicalJson).join(',')}]`;
  if (value && typeof value === 'object') {
    const entries = Object.entries(value as Record<string, unknown>)
      .filter(([, v]) => v !== undefined)
      .sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
    return `{${entries.map(([k, v]) => `${JSON.stringify(k)}:${canonicalJson(v)}`).join(',')}}`;
  }
  return JSON.stringify(value);
}

/**
 * Runs `apply` once per idempotency key (spec §4.4). A repeat of the same
 * request gets the stored answer and changes nothing; the same key with a
 * different request is a 422. Concurrent repeats wait for the first one, so
 * nobody ever sees a 409 (ADR 0001). Errors aren't stored: the transaction
 * rolls back and a retry runs again.
 */
export async function idempotent<T>(
  tx: Tx,
  actor: Actor,
  write: WriteRequest,
  apply: () => Promise<WriteResult<T>>,
): Promise<WriteResult<T>> {
  const key = write.idempotencyKey;
  if (key === undefined) return apply();

  await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${`idem:${actor.businessId}:${key}`}))`);
  const [stored] = await tx
    .select()
    .from(idempotencyKeys)
    .where(and(eq(idempotencyKeys.businessId, actor.businessId), eq(idempotencyKeys.key, key)));
  if (stored) {
    if (!stored.requestHash.equals(write.hash)) {
      throw new AppError(HttpStatus.UNPROCESSABLE_ENTITY, 'idempotency_key_reused', 'This Idempotency-Key was used for a different request.');
    }
    return { status: stored.status, body: stored.body as T, headers: { ...stored.headers, 'Idempotent-Replayed': 'true' } };
  }

  const result = await apply();
  await tx.insert(idempotencyKeys).values({
    businessId: actor.businessId,
    key,
    requestHash: write.hash,
    status: result.status,
    body: result.body ?? null,
    headers: result.headers ?? {},
    actorUserId: actor.userId,
    deviceId: actor.deviceId,
  });
  return result;
}

export interface FeedEntry {
  entity: string;
  entityId: string;
  op: 'upsert' | 'delete';
  data: unknown;
  version: number | null;
  /** The location the row belongs to; null for business-wide data. */
  locationId: string | null;
}

/**
 * Appends rows to the business's change feed (spec §4.6). The numbers come
 * from `businesses.feed_seq`, whose row stays locked until this transaction
 * ends, so a transaction that commits later always gets larger numbers.
 */
export async function appendFeed(tx: Tx, actor: Actor, entries: FeedEntry[]) {
  if (entries.length === 0) return;
  const [{ last }] = await tx
    .update(businesses)
    .set({ feedSeq: sql`${businesses.feedSeq} + ${entries.length}` })
    .where(eq(businesses.id, actor.businessId))
    .returning({ last: businesses.feedSeq });
  const first = last - entries.length + 1;
  await tx.insert(changeFeed).values(
    entries.map((e, i) => ({
      businessId: actor.businessId,
      seq: first + i,
      entity: e.entity,
      entityId: e.entityId,
      op: e.op,
      data: e.op === 'delete' ? null : e.data,
      version: e.version,
      locationId: e.locationId,
      actorUserId: actor.userId,
      deviceId: actor.deviceId,
    })),
  );
}

export interface CommandSpec {
  entity: string;
  entityId: string;
  /** What the actor needs, and where: one permission, or all of several. */
  permission: Permission | readonly Permission[];
  locationId?: string;
  body: unknown;
  /** The phone's time when the command was made (spec §4.13). */
  occurredAt?: Date;
}

/**
 * Applies an append-only command, or quarantines it when its actor was
 * deactivated or lost the permission while the phone was offline (spec §4.3).
 * A quarantined command answers 202 so that what was queued after it still
 * goes through.
 */
export async function command<T>(
  tx: Tx,
  business: BusinessRequest,
  spec: CommandSpec,
  apply: () => Promise<WriteResult<T>>,
): Promise<WriteResult<T | QuarantinedAnswer>> {
  const needed = typeof spec.permission === 'string' ? [spec.permission] : spec.permission;
  if (!business.actorActive) return quarantine(tx, business, spec, 'actor_deactivated', { permission: needed[0] });
  const missing = needed.find((p) => !can(business.access, p, spec.locationId));
  if (missing) return quarantine(tx, business, spec, 'permission_denied', { permission: missing });
  return apply();
}

/** Stores a command for the owner's review instead of applying it. Call it before writing anything else. */
export async function quarantine(
  tx: Tx,
  business: BusinessRequest,
  spec: CommandSpec,
  reason: QuarantineReason,
  details: Record<string, unknown> = {},
): Promise<WriteResult<QuarantinedAnswer>> {
  const id = uuid();
  await tx.insert(quarantinedCommands).values({
    id,
    businessId: business.ctx.businessId,
    entity: spec.entity,
    entityId: spec.entityId,
    body: spec.body ?? {},
    actorUserId: business.actor.userId,
    deviceId: business.actor.deviceId,
    reason,
    details: { ...details, locationId: spec.locationId ?? null },
    occurredAt: spec.occurredAt,
  });
  return { status: HttpStatus.ACCEPTED, body: { status: 'quarantined', quarantineId: id, reason } };
}

/** The last two are for returns (slice 5 spec §4.6, §4.7). */
export type QuarantineReason = 'actor_deactivated' | 'permission_denied' | 'return_exceeds_sale' | 'sale_quarantined';

export interface QuarantinedAnswer {
  status: 'quarantined';
  quarantineId: string;
  reason: string;
}

/** Sends a write's answer: status, headers, body. */
export function send<T>(res: Response, result: WriteResult<T>): T {
  res.status(result.status);
  for (const [name, value] of Object.entries(result.headers ?? {})) res.setHeader(name, value);
  return result.body;
}
