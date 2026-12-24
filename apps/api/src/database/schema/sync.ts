/**
 * Sync tables (slice 2 spec §6). Tenant tables: each has `business_id` and an
 * RLS policy in its migration.
 */
import { bigint, index, integer, jsonb, pgEnum, pgTable, primaryKey, text, uuid, customType } from 'drizzle-orm/pg-core';
import { createdAt, tstz } from './columns.js';
import { devices, users } from './identity.js';
import { businesses } from './tenancy.js';

const bytea = customType<{ data: Buffer }>({ dataType: () => 'bytea' });

export const feedOpEnum = pgEnum('feed_op', ['upsert', 'delete']);

/**
 * Every write to a synced entity, in order. `seq` is per business and comes
 * from `businesses.feed_seq` in the write's transaction, so a row that commits
 * later never has a smaller number. Insert only.
 */
export const changeFeed = pgTable(
  'change_feed',
  {
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    seq: bigint('seq', { mode: 'number' }).notNull(),
    entity: text('entity').notNull(),
    entityId: uuid('entity_id').notNull(),
    op: feedOpEnum('op').notNull(),
    /** The full new state, as the entity's API answer has it. Null for a delete. */
    data: jsonb('data'),
    version: integer('version'),
    /** The location the row belongs to, or null for business-wide data. Pulls are filtered by it. */
    locationId: uuid('location_id'),
    actorUserId: uuid('actor_user_id').references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    createdAt: createdAt(),
  },
  (t) => [primaryKey({ columns: [t.businessId, t.seq] }), index('change_feed_entity_idx').on(t.businessId, t.entity, t.seq)],
);

/** The answer to each write that carried an `Idempotency-Key`, stored with the write. */
export const idempotencyKeys = pgTable(
  'idempotency_keys',
  {
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    key: text('key').notNull(),
    /** SHA-256 of the method, path and body, to refuse the same key with another request. */
    requestHash: bytea('request_hash').notNull(),
    status: integer('status').notNull(),
    body: jsonb('body'),
    /** Response headers to replay, such as `ETag`. */
    headers: jsonb('headers').$type<Record<string, string>>().notNull().default({}),
    actorUserId: uuid('actor_user_id').references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    createdAt: createdAt(),
  },
  (t) => [primaryKey({ columns: [t.businessId, t.key] })],
);

/** Commands whose actor lost permission while offline: stored, not applied (ADR 0001), until an owner reviews them (slice 5 spec §4.7). */
export const quarantinedCommands = pgTable(
  'quarantined_commands',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    entity: text('entity').notNull(),
    entityId: uuid('entity_id').notNull(),
    idempotencyKey: text('idempotency_key'),
    body: jsonb('body').notNull(),
    actorUserId: uuid('actor_user_id')
      .notNull()
      .references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    /** A `QuarantineReason`: `actor_deactivated`, `permission_denied`, … */
    reason: text('reason').notNull(),
    details: jsonb('details'),
    occurredAt: tstz('occurred_at'),
    receivedAt: tstz('received_at').notNull().defaultNow(),
    reviewedAt: tstz('reviewed_at'),
    reviewedBy: uuid('reviewed_by').references(() => users.id),
    /** `accept` or `dismiss`. */
    decision: text('decision'),
    /** Why it was dismissed, or a note on accepting it. */
    reviewNote: text('review_note'),
  },
  (t) => [index('quarantined_commands_open_idx').on(t.businessId, t.reviewedAt)],
);

export type ChangeFeedRow = typeof changeFeed.$inferSelect;
