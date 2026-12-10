import { randomBytes, scrypt, timingSafeEqual } from 'node:crypto';

/**
 * scrypt cost (slice 1b §4.2), OWASP's minimum: 32 MiB and about 0.3 s of one
 * libuv thread per check on a laptop. Stored with each hash, so it can be raised.
 */
const PARAMS = { N: 2 ** 15, r: 8, p: 3 } as const;
const KEY_LENGTH = 32;
const SALT_LENGTH = 16;

export const PASSWORD_MIN = 6;
export const PASSWORD_MAX = 128;

/**
 * The most common passwords of 6 characters or more, refused outright
 * (slice 1b §4.1). Compared lower-cased.
 */
const COMMON = new Set([
  '123456',
  '1234567',
  '12345678',
  '123456789',
  '1234567890',
  '0123456789',
  '654321',
  '987654321',
  '111111',
  '222222',
  '333333',
  '444444',
  '555555',
  '666666',
  '777777',
  '888888',
  '999999',
  '000000',
  '1111111',
  '11111111',
  '00000000',
  '123123',
  '123321',
  '112233',
  '121212',
  '131313',
  '159753',
  '147258',
  '147258369',
  '123654',
  '456789',
  '789456',
  '696969',
  'abc123',
  'abcdef',
  'abcd1234',
  'password',
  'password1',
  'passw0rd',
  'qwerty',
  'qwerty123',
  'qwertyuiop',
  'asdfgh',
  'zxcvbn',
  'iloveyou',
  'letmein',
  'welcome',
  'admin123',
  'monkey',
  'dragon',
  'football',
  'baseball',
  'sunshine',
  'princess',
  'master',
  'shadow',
  'superman',
  'ethiopia',
  'addisababa',
  'vexon123',
]);

/** Why [password] can't be used, or null. Spaces count: a password is exactly what was typed. */
export function passwordProblem(password: string): 'password_too_short' | 'password_too_long' | 'password_too_common' | null {
  // Code points on purpose: what the person counts as characters, near enough (an emoji is one or two).
  // oxlint-disable-next-line typescript/no-misused-spread
  const length = [...password].length;
  if (length < PASSWORD_MIN) return 'password_too_short';
  if (length > PASSWORD_MAX) return 'password_too_long';
  if (COMMON.has(password.toLowerCase())) return 'password_too_common';
  return null;
}

function derive(password: string, salt: Buffer, N: number, r: number, p: number): Promise<Buffer> {
  return new Promise((resolve, reject) =>
    scrypt(password.normalize('NFC'), salt, KEY_LENGTH, { N, r, p, maxmem: 256 * N * r * p }, (error, key) =>
      error ? reject(error) : resolve(key),
    ),
  );
}

/** `scrypt$N$r$p$salt$hash`, base64. */
export async function hashPassword(password: string): Promise<string> {
  const salt = randomBytes(SALT_LENGTH);
  const key = await derive(password, salt, PARAMS.N, PARAMS.r, PARAMS.p);
  return ['scrypt', PARAMS.N, PARAMS.r, PARAMS.p, salt.toString('base64'), key.toString('base64')].join('$');
}

/** Whether [password] matches [stored]. Takes as long for a malformed hash as for a real one. */
export async function verifyPassword(password: string, stored: string): Promise<boolean> {
  const parts = stored.split('$');
  if (parts.length !== 6 || parts[0] !== 'scrypt') return verifyPassword(password, DUMMY_HASH).then(() => false);
  const [, n, r, p, salt, hash] = parts;
  const expected = Buffer.from(hash, 'base64');
  const key = await derive(password, Buffer.from(salt, 'base64'), Number(n), Number(r), Number(p));
  return key.length === expected.length && timingSafeEqual(key, expected);
}

/**
 * Checked when there is no account or no password, so the answer takes as
 * long as a real check and gives nothing away (slice 1b §4.4).
 */
export const DUMMY_HASH = 'scrypt$32768$8$3$AAAAAAAAAAAAAAAAAAAAAA==$AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
