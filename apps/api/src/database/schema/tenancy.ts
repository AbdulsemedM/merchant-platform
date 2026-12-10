/**
 * Tenant tables. Every one has `business_id` and an RLS policy (see the
 * migration). Slice 1 spec §6.
 */
import { sql } from 'drizzle-orm';
import {
  bigint,
  boolean,
  check,
  foreignKey,
  index,
  integer,
  jsonb,
  pgEnum,
  pgTable,
  primaryKey,
  text,
  unique,
  uuid,
} from 'drizzle-orm/pg-core';
import { createdAt, tstz } from './columns.js';
import { devices, users } from './identity.js';

export const businessTypeEnum = pgEnum('business_type', ['wholesale', 'mini_market', 'shop', 'other']);
export const locationKindEnum = pgEnum('location_kind', ['shop', 'warehouse']);
export const membershipStatusEnum = pgEnum('membership_status', ['invited', 'active', 'deactivated']);
export const roleEnum = pgEnum('role', ['owner', 'manager', 'cashier', 'storekeeper']);

export const businesses = pgTable(
  'businesses',
  {
    id: uuid('id').primaryKey(),
    /** Equal to `id`. Present so every tenant table has the same RLS column. */
    businessId: uuid('business_id').notNull(),
    name: text('name').notNull(),
    type: businessTypeEnum('type'),
    phone: text('phone').notNull(),
    city: text('city'),
    address: text('address'),
    tin: text('tin'),
    /** The app locks after this many minutes without a touch (slice 1 spec §3.3). The owner sets it. */
    lockAfterMinutes: integer('lock_after_minutes').notNull().default(5),
    /** Locations may have their own prices (slice 3 spec §4.5). Off: every location uses the business prices. */
    pricesPerLocation: boolean('prices_per_location').notNull().default(false),
    /** The business's sales tax, if any (slice 3 spec §4.11): its name on receipts, its rate in basis points (15% = 1500). */
    taxName: text('tax_name'),
    taxRateBp: integer('tax_rate_bp'),
    /** Whether prices already include the tax. */
    taxIncluded: boolean('tax_included').notNull().default(true),
    /** The last change-feed number handed out (slice 2 spec §4.6). Bumped in each write's own transaction. */
    feedSeq: bigint('feed_seq', { mode: 'number' }).notNull().default(0),
    createdBy: uuid('created_by')
      .notNull()
      .references(() => users.id),
    createdAt: createdAt(),
    version: integer('version').notNull().default(1),
  },
  (t) => [
    check('businesses_business_id_is_id', sql`${t.businessId} = ${t.id}`),
    check('businesses_name_present', sql`length(btrim(${t.name})) > 0`),
    check('businesses_lock_after_range', sql`${t.lockAfterMinutes} BETWEEN 1 AND 60`),
    check('businesses_tax_complete', sql`(${t.taxName} is null) = (${t.taxRateBp} is null)`),
    check('businesses_tax_rate_range', sql`${t.taxRateBp} BETWEEN 0 AND 10000`),
  ],
);

export const locations = pgTable(
  'locations',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    kind: locationKindEnum('kind').notNull(),
    name: text('name').notNull(),
    /** 2–4 upper-case letters/digits; part of transaction numbers. */
    code: text('code').notNull(),
    canSell: boolean('can_sell').notNull(),
    active: boolean('active').notNull().default(true),
    createdAt: createdAt(),
    version: integer('version').notNull().default(1),
  },
  (t) => [
    unique('locations_business_code_key').on(t.businessId, t.code),
    unique('locations_business_id_key').on(t.businessId, t.id),
    check('locations_code_format', sql`${t.code} ~ '^[A-Z0-9]{2,4}$'`),
  ],
);

export const memberships = pgTable(
  'memberships',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    /** Null until an invitation is accepted. */
    userId: uuid('user_id').references(() => users.id),
    invitedEmail: text('invited_email').notNull(),
    invitedName: text('invited_name'),
    status: membershipStatusEnum('status').notNull(),
    /** A role that applies at every location; `owner` is always business-wide. */
    businessWideRole: roleEnum('business_wide_role'),
    invitedBy: uuid('invited_by').references(() => users.id),
    createdAt: createdAt(),
    version: integer('version').notNull().default(1),
  },
  (t) => [
    unique('memberships_business_email_key').on(t.businessId, t.invitedEmail),
    unique('memberships_business_user_key').on(t.businessId, t.userId),
    unique('memberships_business_id_key').on(t.businessId, t.id),
    index('memberships_user_idx').on(t.userId),
    index('memberships_invited_email_idx').on(t.invitedEmail),
    check('memberships_active_has_user', sql`${t.status} = 'invited' or ${t.userId} is not null`),
  ],
);

export const membershipLocations = pgTable(
  'membership_locations',
  {
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    membershipId: uuid('membership_id').notNull(),
    locationId: uuid('location_id').notNull(),
    role: roleEnum('role').notNull(),
  },
  (t) => [
    primaryKey({ columns: [t.membershipId, t.locationId] }),
    // Same-business integrity: the membership and the location belong to this row's business.
    foreignKey({
      name: 'membership_locations_membership_fkey',
      columns: [t.businessId, t.membershipId],
      foreignColumns: [memberships.businessId, memberships.id],
    }).onDelete('cascade'),
    foreignKey({
      name: 'membership_locations_location_fkey',
      columns: [t.businessId, t.locationId],
      foreignColumns: [locations.businessId, locations.id],
    }),
    check('membership_locations_not_owner', sql`${t.role} <> 'owner'`),
  ],
);

export const permissionOverrides = pgTable(
  'permission_overrides',
  {
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    membershipId: uuid('membership_id').notNull(),
    permission: text('permission').notNull(),
    granted: boolean('granted').notNull(),
  },
  (t) => [
    primaryKey({ columns: [t.membershipId, t.permission] }),
    foreignKey({
      name: 'permission_overrides_membership_fkey',
      columns: [t.businessId, t.membershipId],
      foreignColumns: [memberships.businessId, memberships.id],
    }).onDelete('cascade'),
    check('permission_overrides_not_owner', sql`${t.permission} <> 'business.owner'`),
  ],
);

/** A device's per-business code (`D01`, `D02`…), used in transaction numbers. */
export const businessDevices = pgTable(
  'business_devices',
  {
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    deviceId: uuid('device_id')
      .notNull()
      .references(() => devices.id),
    code: integer('code').notNull(),
    createdAt: createdAt(),
    revokedAt: tstz('revoked_at'),
    revokedBy: uuid('revoked_by').references(() => users.id),
  },
  (t) => [primaryKey({ columns: [t.businessId, t.deviceId] }), unique('business_devices_code_key').on(t.businessId, t.code)],
);

/** Append-only: `app_user` may insert and read, never update or delete. */
export const auditLog = pgTable(
  'audit_log',
  {
    id: uuid('id').primaryKey(),
    businessId: uuid('business_id')
      .notNull()
      .references(() => businesses.id),
    actorUserId: uuid('actor_user_id')
      .notNull()
      .references(() => users.id),
    deviceId: uuid('device_id').references(() => devices.id),
    action: text('action').notNull(),
    entity: text('entity').notNull(),
    entityId: uuid('entity_id').notNull(),
    before: jsonb('before'),
    after: jsonb('after'),
    occurredAt: tstz('occurred_at').notNull().defaultNow(),
  },
  (t) => [index('audit_log_business_occurred_idx').on(t.businessId, t.occurredAt)],
);

export type Business = typeof businesses.$inferSelect;
export type Location = typeof locations.$inferSelect;
export type Membership = typeof memberships.$inferSelect;
