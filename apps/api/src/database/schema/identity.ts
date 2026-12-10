/**
 * Global identity tables (no tenant, no RLS): people, sign-in codes, devices
 * and refresh tokens. Slice 1 spec §6, ADR 0004.
 */
import { sql } from 'drizzle-orm';
import { check, index, integer, pgEnum, pgTable, text, uuid } from 'drizzle-orm/pg-core';
import { createdAt, tstz } from './columns.js';

export const languageEnum = pgEnum('language', ['am', 'om', 'en']);
export const codePurposeEnum = pgEnum('code_purpose', ['sign_in']);

export const users = pgTable(
  'users',
  {
    id: uuid('id').primaryKey(),
    /** Stored trimmed and lower-cased; the check keeps it that way. */
    email: text('email').notNull().unique(),
    emailVerifiedAt: tstz('email_verified_at'),
    /** E.164 (`+2519…`/`+2517…`), unverified: it only locates the account (ADR 0004). */
    phone: text('phone').unique(),
    name: text('name'),
    language: languageEnum('language').notNull().default('am'),
    /** `scrypt$N$r$p$salt$hash` (passwords.ts); null until the person sets one (slice 1b §4.2). */
    passwordHash: text('password_hash'),
    passwordChangedAt: tstz('password_changed_at'),
    createdAt: createdAt(),
  },
  (t) => [
    check('users_email_normalized', sql`${t.email} = lower(btrim(${t.email}))`),
    check('users_phone_e164', sql`${t.phone} ~ '^\\+251[79][0-9]{8}$'`),
  ],
);

/** One row per code sent. The code itself is never stored, only its hash. */
export const emailCodes = pgTable(
  'email_codes',
  {
    id: uuid('id').primaryKey(),
    /** Null for a new sign-up, or when the identifier matched no account. */
    userId: uuid('user_id').references(() => users.id, { onDelete: 'cascade' }),
    /** What the person typed, normalized (email or E.164 phone). Rate limits count by it. */
    identifier: text('identifier').notNull(),
    /** Where the code was sent; null when the identifier matched no account. */
    email: text('email'),
    codeHash: text('code_hash').notNull(),
    purpose: codePurposeEnum('purpose').notNull(),
    expiresAt: tstz('expires_at').notNull(),
    attempts: integer('attempts').notNull().default(0),
    consumedAt: tstz('consumed_at'),
    /** Given with a correct code, to set a password once (slice 1b §4.6). Only its hash is kept. */
    passwordTokenHash: text('password_token_hash').unique(),
    passwordTokenExpiresAt: tstz('password_token_expires_at'),
    passwordTokenUsedAt: tstz('password_token_used_at'),
    ip: text('ip'),
    createdAt: createdAt(),
  },
  (t) => [
    index('email_codes_identifier_created_idx').on(t.identifier, t.createdAt),
    index('email_codes_ip_created_idx').on(t.ip, t.createdAt),
  ],
);

/** A wrong password, for the limits on tries (slice 1b §4.3). Rows older than a day can go. */
export const signInFailures = pgTable(
  'sign_in_failures',
  {
    id: uuid('id').primaryKey(),
    /** What was typed, normalized (email or E.164 phone), as for codes. */
    identifier: text('identifier').notNull(),
    ip: text('ip'),
    createdAt: createdAt(),
  },
  (t) => [
    index('sign_in_failures_identifier_created_idx').on(t.identifier, t.createdAt),
    index('sign_in_failures_ip_created_idx').on(t.ip, t.createdAt),
  ],
);

/** An app install. The ID is generated on the device. */
export const devices = pgTable('devices', {
  id: uuid('id').primaryKey(),
  model: text('model'),
  osVersion: text('os_version'),
  appVersion: text('app_version'),
  firstSeenAt: tstz('first_seen_at').notNull().defaultNow(),
  lastSeenAt: tstz('last_seen_at').notNull().defaultNow(),
});

/** Rotating refresh tokens. A reused token revokes its whole family. */
export const refreshTokens = pgTable(
  'refresh_tokens',
  {
    id: uuid('id').primaryKey(),
    familyId: uuid('family_id').notNull(),
    userId: uuid('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    deviceId: uuid('device_id')
      .notNull()
      .references(() => devices.id, { onDelete: 'cascade' }),
    tokenHash: text('token_hash').notNull().unique(),
    expiresAt: tstz('expires_at').notNull(),
    usedAt: tstz('used_at'),
    revokedAt: tstz('revoked_at'),
    createdAt: createdAt(),
  },
  (t) => [index('refresh_tokens_family_idx').on(t.familyId), index('refresh_tokens_user_device_idx').on(t.userId, t.deviceId)],
);

export type User = typeof users.$inferSelect;
export type Device = typeof devices.$inferSelect;
