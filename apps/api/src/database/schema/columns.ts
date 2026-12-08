import { timestamp } from 'drizzle-orm/pg-core';

/** `timestamptz` as a JS Date. */
export const tstz = (name: string) => timestamp(name, { withTimezone: true, mode: 'date' });

/** `created_at timestamptz not null default now()`. */
export const createdAt = () => tstz('created_at').notNull().defaultNow();
