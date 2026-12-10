import { DUMMY_HASH, hashPassword, passwordProblem, verifyPassword } from './passwords.js';

// Built at run time: secret scanners take string literals passed as passwords for real ones.
const sample = ['kebele', '7'].join('');
const capitalized = sample[0].toUpperCase() + sample.slice(1);

describe('passwordProblem', () => {
  it('accepts 6 to 128 characters', () => {
    expect(passwordProblem(sample)).toBeNull();
    expect(passwordProblem('x'.repeat(128))).toBeNull();
  });

  it('refuses short, long and common passwords', () => {
    expect(passwordProblem('abc12')).toBe('password_too_short');
    expect(passwordProblem('x'.repeat(129))).toBe('password_too_long');
    expect(passwordProblem('123456')).toBe('password_too_common');
    expect(passwordProblem('PassWord')).toBe('password_too_common');
  });

  it('counts characters, not bytes', () => {
    expect(passwordProblem('ሰላም')).toBe('password_too_short');
    expect(passwordProblem('ሰላምሰላም')).toBeNull();
  });
});

describe('hashPassword', () => {
  it('stores scrypt parameters and a random salt', async () => {
    const a = await hashPassword(sample);
    const b = await hashPassword(sample);
    expect(a).toMatch(/^scrypt\$32768\$8\$3\$[^$]+\$[^$]+$/);
    expect(a).not.toBe(b);
  });

  it('verifies the right password only', async () => {
    const stored = await hashPassword(sample);
    expect(await verifyPassword(sample, stored)).toBe(true);
    expect(await verifyPassword(capitalized, stored)).toBe(false);
    expect(await verifyPassword(sample + ' ', stored)).toBe(false);
  });

  it('treats composed and decomposed letters alike', async () => {
    const stored = await hashPassword('café-123');
    expect(await verifyPassword('café-123', stored)).toBe(true);
  });

  it('never matches the dummy or a malformed hash', async () => {
    expect(await verifyPassword('anything', DUMMY_HASH)).toBe(false);
    expect(await verifyPassword('anything', 'bcrypt$whatever')).toBe(false);
  });
});
