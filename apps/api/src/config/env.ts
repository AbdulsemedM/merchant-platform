import { z } from 'zod';

/** Environment variables the API needs. Validated once at startup. */
export const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(3000),
  DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
  /** Pool size per API instance. Keep small: Postgres connections are expensive. */
  DATABASE_POOL_MAX: z.coerce.number().int().positive().default(10),
  /** HS256 key for access tokens: at least 32 bytes (`openssl rand -base64 32`). */
  JWT_SECRET: z.string().min(32),
});

export type Env = z.infer<typeof envSchema>;
