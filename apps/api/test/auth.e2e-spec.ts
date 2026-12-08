import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import type { Express } from 'express';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { AppModule } from '../src/app.module.js';
import { Mailer } from '../src/auth/mailer.js';

/** Captures the codes the API would email. */
class FakeMailer extends Mailer {
  readonly sent: { to: string; code: string }[] = [];
  sendSignInCode(to: string, code: string) {
    this.sent.push({ to, code });
    return Promise.resolve();
  }
  lastCodeFor(to: string) {
    return this.sent.findLast((m) => m.to === to)?.code;
  }
}

const randomPhone = () => `09${String(Math.floor(Math.random() * 1e8)).padStart(8, '0')}`;
const randomIp = () => `10.${Math.floor(Math.random() * 256)}.${Math.floor(Math.random() * 256)}.${Math.floor(Math.random() * 256)}`;
const device = () => ({ id: uuid(), model: 'Tecno Spark 8', osVersion: '11', appVersion: '0.1.0' });

describe('Sign-in (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();

  // Each test signs in from its own address, so per-IP limits don't leak between tests or runs.
  const api = (ip = randomIp()) => ({
    post: (path: string, body?: object, token?: string) => {
      const r = request(app.getHttpServer()).post(path).set('X-Forwarded-For', ip);
      if (token) r.set('Authorization', `Bearer ${token}`);
      return r.send(body);
    },
    get: (path: string, token?: string) => {
      const r = request(app.getHttpServer()).get(path).set('X-Forwarded-For', ip);
      return token ? r.set('Authorization', `Bearer ${token}`) : r;
    },
    patch: (path: string, body: object, token: string) =>
      request(app.getHttpServer()).patch(path).set('X-Forwarded-For', ip).set('Authorization', `Bearer ${token}`).send(body),
  });

  async function signUp(http = api()) {
    const email = `owner-${uuid()}@example.com`;
    const start = await http.post('/auth/code/start', { identifier: email, language: 'om' }).expect(202);
    const res = await http
      .post('/auth/code/verify', { challengeId: start.body.challengeId, code: mailer.lastCodeFor(email), device: device(), language: 'om' })
      .expect(200);
    return { email, ...res.body } as { email: string; accessToken: string; refreshToken: string; user: { id: string } };
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(Mailer)
      .useValue(mailer)
      .compile();
    app = moduleRef.createNestApplication<INestApplication<App>>();
    (app.getHttpAdapter().getInstance() as Express).set('trust proxy', true);
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('signs up a new owner by email, then reads and updates the profile', async () => {
    const http = api();
    const email = `New.Owner-${uuid()}@Example.com`;
    const start = await http.post('/auth/code/start', { identifier: `  ${email} `, language: 'om' }).expect(202);
    expect(start.body).toMatchObject({ expiresIn: 600, resendAfter: 60 });
    const code = mailer.lastCodeFor(email.toLowerCase())!;
    expect(code).toMatch(/^\d{6}$/);

    const wrong = code === '000000' ? '111111' : '000000';
    const bad = await http.post('/auth/code/verify', { challengeId: start.body.challengeId, code: wrong, device: device() }).expect(400);
    expect(bad.body).toEqual({ code: 'code_invalid', message: expect.any(String), details: { attemptsLeft: 4 } });

    const ok = await http
      .post('/auth/code/verify', { challengeId: start.body.challengeId, code, device: device(), language: 'om' })
      .expect(200);
    expect(ok.body).toMatchObject({ isNewUser: true, expiresIn: 900, user: { email: email.toLowerCase(), language: 'om', name: null } });

    // A code works once.
    await http.post('/auth/code/verify', { challengeId: start.body.challengeId, code, device: device() }).expect(400);

    await http.get('/me', ok.body.accessToken).expect(200);
    const phone = randomPhone(); // 09XXXXXXXX
    const typed = `${phone.slice(0, 4)} ${phone.slice(4, 7)} ${phone.slice(7)}`;
    const updated = await http.patch('/me', { name: 'Almaz', phone: typed }, ok.body.accessToken).expect(200);
    expect(updated.body).toMatchObject({ name: 'Almaz', phone: `+251${phone.slice(1)}` });
  });

  it('signs in on a second device with the phone number; the code goes to the email', async () => {
    const owner = await signUp();
    const phone = randomPhone();
    await api().patch('/me', { phone }, owner.accessToken).expect(200);

    const http = api();
    const start = await http.post('/auth/code/start', { identifier: phone }).expect(202);
    const code = mailer.lastCodeFor(owner.email);
    const res = await http.post('/auth/code/verify', { challengeId: start.body.challengeId, code, device: device() }).expect(200);
    expect(res.body).toMatchObject({ isNewUser: false, user: { id: owner.user.id } });
  });

  it('answers an unknown phone exactly like a known one, and sends nothing', async () => {
    const before = mailer.sent.length;
    const http = api();
    const start = await http.post('/auth/code/start', { identifier: randomPhone() }).expect(202);
    expect(Object.keys(start.body).sort()).toEqual(['challengeId', 'expiresIn', 'resendAfter']);
    expect(mailer.sent.length).toBe(before);
    const res = await http.post('/auth/code/verify', { challengeId: start.body.challengeId, code: '123456', device: device() }).expect(400);
    expect(res.body.code).toBe('code_invalid');
  });

  it('expires a code after five wrong tries', async () => {
    const http = api();
    const email = `tries-${uuid()}@example.com`;
    const { body } = await http.post('/auth/code/start', { identifier: email }).expect(202);
    const code = mailer.lastCodeFor(email)!;
    const wrong = code === '000000' ? '111111' : '000000';
    for (let left = 4; left >= 1; left--) {
      const r = await http.post('/auth/code/verify', { challengeId: body.challengeId, code: wrong, device: device() }).expect(400);
      expect(r.body.details.attemptsLeft).toBe(left);
    }
    const fifth = await http.post('/auth/code/verify', { challengeId: body.challengeId, code: wrong, device: device() }).expect(400);
    expect(fifth.body.code).toBe('code_expired');
    const right = await http.post('/auth/code/verify', { challengeId: body.challengeId, code, device: device() }).expect(400);
    expect(right.body.code).toBe('code_expired');
  });

  it('refuses a resend within 60 seconds, with Retry-After', async () => {
    const http = api();
    const email = `resend-${uuid()}@example.com`;
    await http.post('/auth/code/start', { identifier: email }).expect(202);
    const res = await http.post('/auth/code/start', { identifier: email }).expect(429);
    expect(res.body.code).toBe('too_many_requests');
    expect(Number(res.headers['retry-after'])).toBeGreaterThan(0);
  });

  it('rejects input that is neither an email nor an Ethiopian mobile number', async () => {
    const res = await api().post('/auth/code/start', { identifier: '0111234567' }).expect(400);
    expect(res.body.code).toBe('invalid_identifier');
    const invalid = await api().post('/auth/code/start', { nope: true }).expect(400);
    expect(invalid.body.code).toBe('bad_request');
  });

  it('rotates refresh tokens and revokes the family when an old one is reused', async () => {
    const { refreshToken: first } = await signUp();
    const http = api();
    const second = await http.post('/auth/refresh', { refreshToken: first }).expect(200);
    expect(second.body.refreshToken).not.toBe(first);
    await api().get('/me', second.body.accessToken).expect(200);

    const reuse = await http.post('/auth/refresh', { refreshToken: first }).expect(401);
    expect(reuse.body.code).toBe('invalid_refresh_token');
    // The legitimate successor is revoked too.
    await http.post('/auth/refresh', { refreshToken: second.body.refreshToken }).expect(401);
  });

  it('logs out by revoking the session', async () => {
    const { accessToken, refreshToken } = await signUp();
    await api().post('/auth/logout', { refreshToken }, accessToken).expect(204);
    await api().post('/auth/refresh', { refreshToken }).expect(401);
  });

  it('keeps private routes closed without a token', async () => {
    const res = await api().get('/me').expect(401);
    expect(res.body.code).toBeTypeOf('string');
    expect(res.headers['www-authenticate']).toContain('Bearer');
  });

  it("refuses a phone already linked to another account", async () => {
    const a = await signUp();
    const b = await signUp();
    const phone = randomPhone();
    await api().patch('/me', { phone }, a.accessToken).expect(200);
    const res = await api().patch('/me', { phone }, b.accessToken).expect(409);
    expect(res.body.code).toBe('phone_taken');
  });
});
