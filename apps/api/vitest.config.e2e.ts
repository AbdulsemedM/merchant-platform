import { loadEnv } from 'vite';
import { defineConfig } from 'vitest/config';

// DATABASE_URL comes from the environment (CI) or apps/api/.env (local; see .env.example).
const fileEnv = loadEnv('test', process.cwd(), '');
// Set on the process too, so globalSetup (migrations) sees it.
process.env.DATABASE_URL ??= fileEnv.DATABASE_URL;

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    globalSetup: ['./test/global-setup.ts'],
    env: {
      DATABASE_URL: process.env.DATABASE_URL ?? fileEnv.DATABASE_URL ?? '',
      JWT_SECRET: process.env.JWT_SECRET ?? fileEnv.JWT_SECRET ?? 'e2e-tests-only-not-a-real-secret-0000000',
    },
  },
});
