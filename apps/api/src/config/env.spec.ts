import { envSchema } from './env.js';

const JWT_SECRET = 'x'.repeat(32);

describe('envSchema', () => {
  it('applies defaults', () => {
    const env = envSchema.parse({ DATABASE_URL: 'postgres://u:p@localhost:5432/db', JWT_SECRET });
    expect(env).toMatchObject({ NODE_ENV: 'development', PORT: 3000, DATABASE_POOL_MAX: 10 });
  });

  it('requires a postgres DATABASE_URL', () => {
    expect(envSchema.safeParse({}).success).toBe(false);
    expect(envSchema.safeParse({ DATABASE_URL: 'mysql://u:p@localhost/db', JWT_SECRET }).success).toBe(false);
  });

  it('requires a JWT secret of at least 32 bytes', () => {
    const base = { DATABASE_URL: 'postgres://localhost/db' };
    expect(envSchema.safeParse(base).success).toBe(false);
    expect(envSchema.safeParse({ ...base, JWT_SECRET: 'short' }).success).toBe(false);
  });

  it('coerces numeric strings', () => {
    const env = envSchema.parse({ DATABASE_URL: 'postgresql://localhost/db', PORT: '8080', JWT_SECRET });
    expect(env.PORT).toBe(8080);
  });
});
