import type { INestApplication } from '@nestjs/common';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { eq, sql } from 'drizzle-orm';
import { v7 as uuid } from 'uuid';
import { AUTH_LIMITS } from '../src/auth/auth.service.js';
import { emailCodes } from '../src/database/schema/identity.js';
import { TenantDb } from '../src/database/tenant-db.js';
import { createTestApp, FakeMailer, randomIp, randomPhone } from './helpers.js';

// Sample passwords are built at run time: secret scanners take string
// literals passed as passwords for real ones.
const sample = (word: string) => [word, 'sample', '42'].join('-');
const first = sample('kebele');
const second = sample('tena');
const wrong = sample('wrong');

const device = () => ({ id: uuid(), model: 'Tecno Spark 8', osVersion: '11', appVersion: '0.1.0' });

/** Slice 1b: passwords, so a sign-in needs no email. */
describe('Passwords (e2e, real database)', () => {
  let app: INestApplication<App>;
  const mailer = new FakeMailer();

  const api = (ip = randomIp()) => {
    const http = () => request(app.getHttpServer());
    const auth = (r: request.Test, token?: string) => (token ? r.set('Authorization', `Bearer ${token}`) : r);
    return {
      post: (path: string, body?: object, token?: string) => auth(http().post(path).set('X-Forwarded-For', ip), token).send(body),
      put: (path: string, body: object, token: string) => auth(http().put(path).set('X-Forwarded-For', ip), token).send(body),
      patch: (path: string, body: object, token: string) => auth(http().patch(path).set('X-Forwarded-For', ip), token).send(body),
    };
  };

  /** Moves earlier codes for [email] back two minutes, past the 60-second resend wait. */
  const allowAnotherCode = (email: string) =>
    app.get(TenantDb).anonymous((tx) =>
      tx
        .update(emailCodes)
        .set({ createdAt: sql`${emailCodes.createdAt} - interval '2 minutes'` })
        .where(eq(emailCodes.identifier, email)),
    );

  /** Proves an email with a code; answers the verify body. */
  async function verifyEmail(email: string, http = api()) {
    await allowAnotherCode(email);
    const start = await http.post('/auth/code/start', { identifier: email }).expect(202);
    const res = await http
      .post('/auth/code/verify', { challengeId: start.body.challengeId, code: mailer.lastCodeFor(email), device: device() })
      .expect(200);
    return res.body as {
      accessToken: string;
      refreshToken: string;
      user: { id: string };
      isNewUser: boolean;
      hasPassword: boolean;
      passwordToken: string;
    };
  }

  /** Creates an account the way the app does: code, then phone and password. */
  async function createAccount(password = first) {
    const email = `owner-${uuid()}@example.com`;
    const http = api();
    const verified = await verifyEmail(email, http);
    const phone = randomPhone();
    await http.patch('/me', { name: 'Almaz', phone }, verified.accessToken).expect(200);
    await http.put('/me/password', { password, passwordToken: verified.passwordToken }, verified.accessToken).expect(204);
    return { email, phone, password, token: verified.accessToken };
  }

  const signIn = (identifier: string, password: string, http = api()) =>
    http.post('/auth/password/sign-in', { identifier, password, device: device() });

  beforeAll(async () => {
    app = await createTestApp(mailer);
  });

  afterAll(async () => {
    await app.close();
  });

  it('tells a new account it has no password yet, and gives a one-time token to set it', async () => {
    const verified = await verifyEmail(`new-${uuid()}@example.com`);
    expect(verified).toMatchObject({ isNewUser: true, hasPassword: false });
    expect(verified.passwordToken).toEqual(expect.any(String));
  });

  it('signs in with email or phone and the password, without sending an email', async () => {
    const account = await createAccount();
    const sent = mailer.codes.length;

    const byEmail = await signIn(account.email, account.password).expect(200);
    expect(byEmail.body).toMatchObject({ hasPassword: true, isNewUser: false });
    expect(byEmail.body.accessToken).toEqual(expect.any(String));
    expect(byEmail.body.refreshToken).toEqual(expect.any(String));

    const typed = `${account.phone.slice(0, 4)} ${account.phone.slice(4, 7)} ${account.phone.slice(7)}`;
    await signIn(typed, account.password).expect(200);
    await signIn(account.email.toUpperCase(), account.password).expect(200);

    expect(mailer.codes.length).toBe(sent);
  });

  it('gives the same answer for a wrong password, an unknown account and an account without one', async () => {
    const account = await createAccount();
    const noPassword = `nopass-${uuid()}@example.com`;
    await verifyEmail(noPassword);

    const answers = await Promise.all([
      signIn(account.email, wrong).expect(401),
      signIn(`nobody-${uuid()}@example.com`, first).expect(401),
      signIn(noPassword, first).expect(401),
    ]);
    for (const res of answers) expect(res.body).toMatchObject({ code: 'invalid_credentials' });
    expect(new Set(answers.map((r) => r.body.message)).size).toBe(1);
  });

  it('a refresh token from a password sign-in works', async () => {
    const account = await createAccount();
    const res = await signIn(account.email, account.password).expect(200);
    await api().post('/auth/refresh', { refreshToken: res.body.refreshToken }).expect(200);
  });

  // Each check is a deliberately slow hash: these tests make dozens.
  it(
    `blocks an account after ${AUTH_LIMITS.passwordFailuresPerAccount} wrong passwords, by email and phone together`,
    { timeout: 60_000 },
    async () => {
      const account = await createAccount();
      const half = AUTH_LIMITS.passwordFailuresPerAccount / 2;
      for (let i = 0; i < half; i++) await signIn(account.email, `wrong-${i}`).expect(401);
      for (let i = 0; i < half; i++) await signIn(account.phone, `wrong-${i}`).expect(401);

      const blocked = await signIn(account.email, account.password).expect(429);
      expect(blocked.body.code).toBe('too_many_requests');
      expect(Number(blocked.headers['retry-after'])).toBeGreaterThan(0);
      // A code still works: Forgot password is the way out.
      await verifyEmail(account.email);
    },
  );

  it(`blocks a network address after ${AUTH_LIMITS.passwordFailuresPerIp} wrong passwords`, { timeout: 60_000 }, async () => {
    const http = api();
    // Different accounts, so they run side by side.
    await Promise.all(
      Array.from({ length: AUTH_LIMITS.passwordFailuresPerIp }, (_, i) =>
        signIn(`guess-${i}-${uuid()}@example.com`, first, http).expect(401),
      ),
    );
    await signIn(`guess-${uuid()}@example.com`, first, http).expect(429);
  });

  it('uses a password token once, and only for its own account', async () => {
    const email = `owner-${uuid()}@example.com`;
    const verified = await verifyEmail(email);
    const other = await verifyEmail(`other-${uuid()}@example.com`);
    const http = api();

    const stolen = await http
      .put('/me/password', { password: first, passwordToken: verified.passwordToken }, other.accessToken)
      .expect(400);
    expect(stolen.body.code).toBe('password_token_invalid');

    await http.put('/me/password', { password: first, passwordToken: verified.passwordToken }, verified.accessToken).expect(204);
    const again = await http
      .put('/me/password', { password: sample('other'), passwordToken: verified.passwordToken }, verified.accessToken)
      .expect(400);
    expect(again.body.code).toBe('password_token_invalid');
    await signIn(email, first).expect(200);
  });

  it('resets a forgotten password with a code', async () => {
    const account = await createAccount();
    const verified = await verifyEmail(account.email);
    expect(verified).toMatchObject({ isNewUser: false, hasPassword: true });
    await api().put('/me/password', { password: second, passwordToken: verified.passwordToken }, verified.accessToken).expect(204);

    await signIn(account.email, account.password).expect(401);
    await signIn(account.email, second).expect(200);
  });

  it('changes the password with the current one', async () => {
    const account = await createAccount();
    const http = api();
    const refused = await http.put('/me/password', { password: second, currentPassword: wrong }, account.token).expect(401);
    expect(refused.body.code).toBe('invalid_credentials');

    await http.put('/me/password', { password: second, currentPassword: account.password }, account.token).expect(204);
    await signIn(account.email, second).expect(200);
  });

  it('refuses short, common and ambiguous requests', async () => {
    const verified = await verifyEmail(`owner-${uuid()}@example.com`);
    const http = api();
    const put = (body: object) => http.put('/me/password', body, verified.accessToken).expect(400);

    expect((await put({ password: 'x'.repeat(5), passwordToken: verified.passwordToken })).body.code).toBe('password_too_short');
    expect((await put({ password: ['password', '1'].join(''), passwordToken: verified.passwordToken })).body.code).toBe(
      'password_too_common',
    );
    await put({ password: first });
    await put({ password: first, passwordToken: verified.passwordToken, currentPassword: 'x' });
    // The refused tries didn't spend the token.
    await http.put('/me/password', { password: first, passwordToken: verified.passwordToken }, verified.accessToken).expect(204);
  });

  it('needs a token for setting a password', async () => {
    await api().put('/me/password', { password: first, passwordToken: 'x' }, 'not-a-token').expect(401);
  });

  it('keeps the phone number: it can be changed, not removed', async () => {
    const account = await createAccount();
    const http = api();
    const removed = await http.patch('/me', { phone: null }, account.token).expect(400);
    expect(removed.body.code).toBe('phone_required');
    await http.patch('/me', { phone: '' }, account.token).expect(400);
    await http.patch('/me', { phone: randomPhone() }, account.token).expect(200);
  });
});
