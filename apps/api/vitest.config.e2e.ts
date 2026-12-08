import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    // Matches infra/docker-compose.yml. CI sets DATABASE_URL to its service container.
    env: { DATABASE_URL: process.env.DATABASE_URL ?? 'postgres://stock:stock@localhost:55432/stock' },
  },
});
