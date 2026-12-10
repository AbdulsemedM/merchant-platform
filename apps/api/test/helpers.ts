import type { INestApplication, Type } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import type { Express } from 'express';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { AppModule } from '../src/app.module.js';
import { Mailer } from '../src/auth/mailer.js';

/** Captures what the API would email. */
export class FakeMailer extends Mailer {
  readonly codes: { to: string; code: string }[] = [];
  readonly invitations: { to: string; businessName: string }[] = [];
  sendSignInCode(to: string, code: string) {
    this.codes.push({ to, code });
    return Promise.resolve();
  }
  sendInvitation(to: string, businessName: string) {
    this.invitations.push({ to, businessName });
    return Promise.resolve();
  }
  lastCodeFor(to: string) {
    return this.codes.findLast((m) => m.to === to)?.code;
  }
}

/** The app with `mailer` capturing email. `extra` adds test-only modules. */
export async function createTestApp(mailer: FakeMailer, extra: Type[] = []) {
  const moduleRef = await Test.createTestingModule({ imports: [AppModule, ...extra] })
    .overrideProvider(Mailer)
    .useValue(mailer)
    .compile();
  const app = moduleRef.createNestApplication<INestApplication<App>>();
  (app.getHttpAdapter().getInstance() as Express).set('trust proxy', true);
  await app.init();
  return app;
}

export const randomIp = () =>
  `10.${Math.floor(Math.random() * 256)}.${Math.floor(Math.random() * 256)}.${Math.floor(Math.random() * 256)}`;
export const randomPhone = () => `09${String(Math.floor(Math.random() * 1e8)).padStart(8, '0')}`;

/** A signed-in person on a device, with a small request helper. */
export interface Session {
  email: string;
  userId: string;
  deviceId: string;
  token: string;
  refreshToken: string;
  /** Spends the refresh token; answers 200 with a new pair or 401. */
  refresh: () => request.Test;
  get: (path: string) => request.Test;
  post: (path: string, body?: object) => request.Test;
  patch: (path: string, body: object) => request.Test;
  put: (path: string, body: object) => request.Test;
}

/** Signs `email` in on `deviceId`: a new phone unless given, so two people can share one. */
export async function signUp(
  app: INestApplication<App>,
  mailer: FakeMailer,
  email = `user-${uuid()}@example.com`,
  deviceId = uuid(),
): Promise<Session> {
  const ip = randomIp();
  const http = () => request(app.getHttpServer());
  const start = await http().post('/auth/code/start').set('X-Forwarded-For', ip).send({ identifier: email }).expect(202);
  const res = await http()
    .post('/auth/code/verify')
    .set('X-Forwarded-For', ip)
    .send({ challengeId: start.body.challengeId, code: mailer.lastCodeFor(email), device: { id: deviceId, model: 'Tecno Spark 8' } })
    .expect(200);
  const token = res.body.accessToken as string;
  const auth = (r: request.Test) => r.set('X-Forwarded-For', ip).set('Authorization', `Bearer ${token}`);
  return {
    email,
    userId: res.body.user.id,
    deviceId,
    token,
    refreshToken: res.body.refreshToken,
    refresh: () => http().post('/auth/refresh').set('X-Forwarded-For', ip).send({ refreshToken: res.body.refreshToken }),
    get: (path) => auth(http().get(path)),
    post: (path, body) => auth(http().post(path)).send(body),
    patch: (path, body) => auth(http().patch(path)).send(body),
    put: (path, body) => auth(http().put(path)).send(body),
  };
}
