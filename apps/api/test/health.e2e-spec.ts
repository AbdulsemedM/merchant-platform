import type { INestApplication } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';

async function createApp(overrides?: (builder: ReturnType<typeof Test.createTestingModule>) => void) {
  const builder = Test.createTestingModule({ imports: [AppModule] });
  overrides?.(builder);
  const app = (await builder.compile()).createNestApplication<INestApplication<App>>();
  await app.init();
  return app;
}

describe('Health (e2e, real database)', () => {
  let app: INestApplication<App>;
  beforeAll(async () => {
    app = await createApp();
  });
  afterAll(async () => {
    await app.close();
  });

  it('GET /health is ok without touching the database', async () => {
    await request(app.getHttpServer()).get('/health').expect(200, { status: 'ok' });
  });

  it('GET /ready reports the database up', async () => {
    const res = await request(app.getHttpServer()).get('/ready').expect(200);
    expect(res.body.status).toBe('ok');
    expect(res.body.info.database.status).toBe('up');
  });
});

describe('Health (e2e, database down)', () => {
  let app: INestApplication<App>;
  beforeAll(async () => {
    const brokenDb = {
      execute: () => Promise.reject(new Error('connection refused')),
      $client: { end: async () => {} },
    };
    app = await createApp((b) => b.overrideProvider(getDrizzleToken()).useValue(brokenDb));
  });
  afterAll(async () => {
    await app.close();
  });

  it('GET /health stays ok', async () => {
    await request(app.getHttpServer()).get('/health').expect(200);
  });

  it('GET /ready is 503 with the database marked down', async () => {
    const res = await request(app.getHttpServer()).get('/ready').expect(503);
    expect(res.body.code).toBe('service_unavailable');
    expect(res.body.details.error.database.status).toBe('down');
  });
});
