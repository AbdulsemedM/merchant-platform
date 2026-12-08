import { normalizePhone, parseIdentifier } from './identifier.js';

describe('normalizePhone', () => {
  it.each([
    ['0911234567', '+251911234567'],
    ['911234567', '+251911234567'],
    ['251911234567', '+251911234567'],
    ['+251 911 23 45 67', '+251911234567'],
    ['0711-234-567', '+251711234567'],
    ['(+251) 711.234.567', '+251711234567'],
  ])('normalizes %s', (raw, expected) => {
    expect(normalizePhone(raw)).toBe(expected);
  });

  it.each(['0111234567', '091123456', '09112345678', '+254711234567', 'abc', ''])('rejects %s', (raw) => {
    expect(normalizePhone(raw)).toBeNull();
  });
});

describe('parseIdentifier', () => {
  it('treats anything with @ as an email, trimmed and lower-cased', () => {
    expect(parseIdentifier('  Abebe@Example.COM ')).toEqual({ kind: 'email', value: 'abebe@example.com' });
  });

  it('rejects a malformed email rather than trying it as a phone', () => {
    expect(parseIdentifier('abebe@')).toBeNull();
  });

  it('parses phone numbers', () => {
    expect(parseIdentifier('0911234567')).toEqual({ kind: 'phone', value: '+251911234567' });
  });
});
