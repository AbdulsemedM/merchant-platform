import { loadEnv } from 'vite';
import { defineConfig } from 'vitest/config';

// DATABASE_URL comes from the environment (CI) or apps/api/.env (local; see .env.example).
const fileEnv = loadEnv('test', process.cwd(), '');

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    env: { DATABASE_URL: process.env.DATABASE_URL ?? fileEnv.DATABASE_URL ?? '' },
  },
});
