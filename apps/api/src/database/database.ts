import type { NodePgDatabase } from 'drizzle-orm/node-postgres';
import type { relations } from './relations.js';

/** The injected Drizzle database (`@InjectDrizzle()`). Use it only through `TenantDb`. */
export type Database = NodePgDatabase<typeof relations>;
