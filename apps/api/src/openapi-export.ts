/**
 * Writes the OpenAPI document to packages/api-contract/openapi.json without
 * starting the HTTP server. The Postgres pool connects lazily, so no database
 * is needed. Run: pnpm --filter api openapi
 */
import { writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { NestFactory } from '@nestjs/core';
import { buildOpenApiDocument } from './openapi.js';

// Set before AppModule is loaded: ConfigModule validates the environment on import.
process.env.DATABASE_URL ??= 'postgres://unused:unused@localhost:5432/unused';
process.env.JWT_SECRET ??= 'openapi-export-only-not-a-real-secret-0000';
const { AppModule } = await import('./app.module.js');

const app = await NestFactory.create(AppModule, { logger: ['error'] });
const document = buildOpenApiDocument(app);
const out = resolve(import.meta.dirname, '../../../packages/api-contract/openapi.json');
await writeFile(out, JSON.stringify(document, null, 2) + '\n');
await app.close();
console.log(`OpenAPI written to ${out}`);
