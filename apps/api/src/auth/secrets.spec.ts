import { codeMatches, generateCode, generateRefreshToken, hashCode, hashToken } from './secrets.js';

describe('secrets', () => {
  it('generates 6-digit codes', () => {
    for (let i = 0; i < 200; i++) expect(generateCode()).toMatch(/^\d{6}$/);
  });

  it('binds a code hash to its challenge', () => {
    const hash = hashCode('challenge-a', '123456');
    expect(codeMatches('challenge-a', '123456', hash)).toBe(true);
    expect(codeMatches('challenge-a', '123457', hash)).toBe(false);
    expect(codeMatches('challenge-b', '123456', hash)).toBe(false);
  });

  it('never stores the code or token in the clear', () => {
    expect(hashCode('c', '123456')).not.toContain('123456');
    const token = generateRefreshToken();
    expect(hashToken(token)).not.toBe(token);
    expect(token.length).toBeGreaterThanOrEqual(43);
  });
});
