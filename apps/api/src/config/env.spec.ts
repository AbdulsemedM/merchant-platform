import { envSchema } from './env.js';

describe('envSchema', () => {
  it('applies defaults', () => {
    const env = envSchema.parse({ DATABASE_URL: 'postgres://u:p@localhost:5432/db' });
    expect(env).toMatchObject({ NODE_ENV: 'development', PORT: 3000, DATABASE_POOL_MAX: 10 });
  });

  it('requires a postgres DATABASE_URL', () => {
    expect(envSchema.safeParse({}).success).toBe(false);
    expect(envSchema.safeParse({ DATABASE_URL: 'mysql://u:p@localhost/db' }).success).toBe(false);
  });

  it('coerces numeric strings', () => {
    const env = envSchema.parse({ DATABASE_URL: 'postgresql://localhost/db', PORT: '8080' });
    expect(env.PORT).toBe(8080);
  });
});
