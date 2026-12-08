import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { TokenService } from '@nestjs/authentication';
import { and, count, desc, eq, gt, isNull, sql } from 'drizzle-orm';
import { v7 as uuid } from 'uuid';
import { AppError } from '../common/app-error.js';
import { devices, emailCodes, refreshTokens, users, type User } from '../database/schema.js';
import { TenantDb, type Tx } from '../database/tenant-db.js';
import type { Identifier } from './identifier.js';
import { type Language, Mailer } from './mailer.js';
import { codeMatches, generateCode, generateRefreshToken, hashCode, hashToken } from './secrets.js';

/** Limits from slice 1 spec §4.2–4.3. */
export const AUTH_LIMITS = {
  codeTtlMs: 10 * 60_000,
  maxAttempts: 5,
  resendAfterMs: 60_000,
  codesPerIdentifierPerHour: 5,
  codesPerIpPerHour: 20,
  refreshIdleMs: 90 * 24 * 3600_000,
} as const;

const HOUR_MS = 3600_000;

export interface DeviceInfo {
  id: string;
  model?: string;
  osVersion?: string;
  appVersion?: string;
}

export interface PublicUser {
  id: string;
  email: string;
  name: string | null;
  phone: string | null;
  language: Language;
}

export const toPublicUser = (u: User): PublicUser => ({
  id: u.id,
  email: u.email,
  name: u.name,
  phone: u.phone,
  language: u.language,
});

type VerifyOutcome =
  | { ok: true; user: User; isNewUser: boolean; refreshToken: string; deviceId: string }
  | { ok: false; error: 'code_expired' }
  | { ok: false; error: 'code_invalid'; attemptsLeft: number };

type RefreshOutcome =
  | { ok: true; userId: string; deviceId: string; refreshToken: string }
  | { ok: false; reused: boolean };

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly db: TenantDb,
    private readonly tokens: TokenService,
    private readonly mailer: Mailer,
  ) {}

  /**
   * Starts a sign-in. The answer is the same whether or not the identifier
   * belongs to an account: an unknown email starts a sign-up, an unknown phone
   * gets a challenge whose code was sent nowhere.
   */
  async start(identifier: Identifier, ip: string | undefined, language: Language) {
    const now = Date.now();
    const result = await this.db.anonymous(async (tx) => {
      // Serialize starts for one identifier so limits hold under concurrent requests.
      await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${identifier.value}))`);
      await this.enforceStartLimits(tx, identifier.value, ip, now);

      const [user] = await tx
        .select()
        .from(users)
        .where(identifier.kind === 'email' ? eq(users.email, identifier.value) : eq(users.phone, identifier.value));
      const sendTo = user?.email ?? (identifier.kind === 'email' ? identifier.value : null);

      const id = uuid();
      const code = generateCode();
      await tx.insert(emailCodes).values({
        id,
        userId: user?.id ?? null,
        identifier: identifier.value,
        email: sendTo,
        codeHash: hashCode(id, code),
        purpose: 'sign_in',
        expiresAt: new Date(now + AUTH_LIMITS.codeTtlMs),
        ip,
      });
      return { id, code, sendTo, language: user?.language ?? language };
    });

    // After commit, and not awaited, so the response time doesn't depend on whether an account exists.
    if (result.sendTo) {
      this.mailer
        .sendSignInCode(result.sendTo, result.code, result.language)
        .catch((error: unknown) => this.logger.error(`Sending a sign-in code failed: ${String(error)}`));
    }
    return {
      challengeId: result.id,
      expiresIn: AUTH_LIMITS.codeTtlMs / 1000,
      resendAfter: AUTH_LIMITS.resendAfterMs / 1000,
    };
  }

  private async enforceStartLimits(tx: Tx, identifier: string, ip: string | undefined, now: number) {
    const hourAgo = new Date(now - HOUR_MS);
    const recent = await tx
      .select({ createdAt: emailCodes.createdAt })
      .from(emailCodes)
      .where(and(eq(emailCodes.identifier, identifier), gt(emailCodes.createdAt, hourAgo)))
      .orderBy(desc(emailCodes.createdAt));

    if (recent.length > 0) {
      const sinceLast = now - recent[0].createdAt.getTime();
      if (sinceLast < AUTH_LIMITS.resendAfterMs) throw tooMany(AUTH_LIMITS.resendAfterMs - sinceLast);
    }
    if (recent.length >= AUTH_LIMITS.codesPerIdentifierPerHour) {
      const oldest = recent[recent.length - 1].createdAt.getTime();
      throw tooMany(oldest + HOUR_MS - now);
    }
    if (ip) {
      const [{ n }] = await tx
        .select({ n: count() })
        .from(emailCodes)
        .where(and(eq(emailCodes.ip, ip), gt(emailCodes.createdAt, hourAgo)));
      if (n >= AUTH_LIMITS.codesPerIpPerHour) throw tooMany(HOUR_MS);
    }
  }

  /** Checks a code. On success registers the device and signs the user in. */
  async verify(challengeId: string, code: string, device: DeviceInfo, language: Language) {
    const outcome = await this.db.anonymous((tx) => this.verifyInTx(tx, challengeId, code, device, language));
    // Thrown after commit, so failed attempts are counted.
    if (!outcome.ok) {
      if (outcome.error === 'code_expired') {
        throw new AppError(HttpStatus.BAD_REQUEST, 'code_expired', 'This code has expired or was used too many times. Request a new code.');
      }
      throw new AppError(HttpStatus.BAD_REQUEST, 'code_invalid', 'The code is not correct.', {
        attemptsLeft: outcome.attemptsLeft,
      });
    }
    const access = await this.issueAccess(outcome.user.id, outcome.deviceId);
    return {
      ...access,
      refreshToken: outcome.refreshToken,
      user: toPublicUser(outcome.user),
      isNewUser: outcome.isNewUser,
    };
  }

  private async verifyInTx(tx: Tx, challengeId: string, code: string, device: DeviceInfo, language: Language): Promise<VerifyOutcome> {
    const now = new Date();
    const [challenge] = await tx.select().from(emailCodes).where(eq(emailCodes.id, challengeId)).for('update');
    if (!challenge || challenge.consumedAt || challenge.expiresAt <= now || challenge.attempts >= AUTH_LIMITS.maxAttempts) {
      return { ok: false, error: 'code_expired' };
    }

    // A challenge for an unknown phone has nowhere its code went: it can't succeed.
    const deliverable = challenge.email !== null;
    if (!deliverable || !codeMatches(challenge.id, code, challenge.codeHash)) {
      const attempts = challenge.attempts + 1;
      await tx.update(emailCodes).set({ attempts }).where(eq(emailCodes.id, challenge.id));
      const attemptsLeft = AUTH_LIMITS.maxAttempts - attempts;
      return attemptsLeft > 0 ? { ok: false, error: 'code_invalid', attemptsLeft } : { ok: false, error: 'code_expired' };
    }

    await tx.update(emailCodes).set({ consumedAt: now }).where(eq(emailCodes.id, challenge.id));
    const { user, isNewUser } = await this.findOrCreateUser(tx, challenge.userId, challenge.email!, language, now);

    await tx
      .insert(devices)
      .values({ id: device.id, model: device.model, osVersion: device.osVersion, appVersion: device.appVersion })
      .onConflictDoUpdate({
        target: devices.id,
        set: { model: device.model, osVersion: device.osVersion, appVersion: device.appVersion, lastSeenAt: now },
      });

    const refreshToken = await this.insertRefreshToken(tx, uuid(), user.id, device.id, now);
    return { ok: true, user, isNewUser, refreshToken, deviceId: device.id };
  }

  private async findOrCreateUser(tx: Tx, userId: string | null, email: string, language: Language, now: Date) {
    if (userId) {
      const [user] = await tx
        .update(users)
        .set({ emailVerifiedAt: sql`coalesce(${users.emailVerifiedAt}, ${now})` })
        .where(eq(users.id, userId))
        .returning();
      if (user) return { user, isNewUser: false };
    }
    // New sign-up. Another sign-up for the same email may have finished first.
    const [created] = await tx
      .insert(users)
      .values({ id: uuid(), email, emailVerifiedAt: now, language })
      .onConflictDoNothing({ target: users.email })
      .returning();
    if (created) return { user: created, isNewUser: true };
    const [existing] = await tx.select().from(users).where(eq(users.email, email));
    return { user: existing, isNewUser: false };
  }

  /** Spends a refresh token and returns a new pair. A reused token revokes its whole family. */
  async refresh(refreshToken: string) {
    const outcome = await this.db.anonymous((tx) => this.refreshInTx(tx, refreshToken));
    if (!outcome.ok) {
      if (outcome.reused) this.logger.warn('A rotated refresh token was reused; its family was revoked');
      throw new AppError(HttpStatus.UNAUTHORIZED, 'invalid_refresh_token', 'Sign in again.');
    }
    const access = await this.issueAccess(outcome.userId, outcome.deviceId);
    return { ...access, refreshToken: outcome.refreshToken };
  }

  private async refreshInTx(tx: Tx, refreshToken: string): Promise<RefreshOutcome> {
    const now = new Date();
    const [token] = await tx
      .select()
      .from(refreshTokens)
      .where(eq(refreshTokens.tokenHash, hashToken(refreshToken)))
      .for('update');
    if (!token || token.revokedAt || token.expiresAt <= now) return { ok: false, reused: false };
    if (token.usedAt) {
      await tx
        .update(refreshTokens)
        .set({ revokedAt: now })
        .where(and(eq(refreshTokens.familyId, token.familyId), isNull(refreshTokens.revokedAt)));
      return { ok: false, reused: true };
    }
    await tx.update(refreshTokens).set({ usedAt: now }).where(eq(refreshTokens.id, token.id));
    await tx.update(devices).set({ lastSeenAt: now }).where(eq(devices.id, token.deviceId));
    const next = await this.insertRefreshToken(tx, token.familyId, token.userId, token.deviceId, now);
    return { ok: true, userId: token.userId, deviceId: token.deviceId, refreshToken: next };
  }

  /** Ends this device's session for `userId`. Unknown tokens are ignored (RFC 7009). */
  async logout(userId: string, refreshToken: string) {
    await this.db.anonymous(async (tx) => {
      const [token] = await tx
        .select({ familyId: refreshTokens.familyId })
        .from(refreshTokens)
        .where(and(eq(refreshTokens.tokenHash, hashToken(refreshToken)), eq(refreshTokens.userId, userId)));
      if (!token) return;
      await tx
        .update(refreshTokens)
        .set({ revokedAt: new Date() })
        .where(and(eq(refreshTokens.familyId, token.familyId), isNull(refreshTokens.revokedAt)));
    });
  }

  private async insertRefreshToken(tx: Tx, familyId: string, userId: string, deviceId: string, now: Date) {
    const token = generateRefreshToken();
    await tx.insert(refreshTokens).values({
      id: uuid(),
      familyId,
      userId,
      deviceId,
      tokenHash: hashToken(token),
      expiresAt: new Date(now.getTime() + AUTH_LIMITS.refreshIdleMs),
    });
    return token;
  }

  private async issueAccess(userId: string, deviceId: string) {
    const { accessToken, expiresIn } = await this.tokens.issue(userId, { claims: { did: deviceId }, method: 'otp' });
    return { accessToken, expiresIn };
  }
}

function tooMany(retryAfterMs: number) {
  const seconds = Math.max(1, Math.ceil(retryAfterMs / 1000));
  return new AppError(
    HttpStatus.TOO_MANY_REQUESTS,
    'too_many_requests',
    'Too many codes requested. Try again later.',
    { retryAfter: seconds },
    { 'Retry-After': String(seconds) },
  );
}
