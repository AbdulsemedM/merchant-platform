import type { NodePgDatabase } from 'drizzle-orm/node-postgres';
import type * as schema from './schema.js';

/** The injected Drizzle database (`@InjectDrizzle()`). */
export type Database = NodePgDatabase<typeof schema>;
