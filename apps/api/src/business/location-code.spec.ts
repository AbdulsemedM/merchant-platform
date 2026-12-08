import { formatDeviceCode, LOCATION_CODE, suggestLocationCode } from './location-code.js';

describe('suggestLocationCode', () => {
  it('uses the first two Latin letters of the name', () => {
    expect(suggestLocationCode('Merkato shop', 'shop', [])).toBe('ME1');
  });

  it('skips codes already taken', () => {
    expect(suggestLocationCode('Merkato', 'shop', ['ME1', 'ME2'])).toBe('ME3');
  });

  it('falls back for names without Latin letters', () => {
    expect(suggestLocationCode('መርካቶ ሱቅ', 'shop', [])).toBe('LO1');
    expect(suggestLocationCode('መጋዘን', 'warehouse', [])).toBe('WH1');
  });

  it('always produces a valid code', () => {
    const taken = Array.from({ length: 99 }, (_, i) => `ME${i + 1}`);
    const code = suggestLocationCode('Merkato', 'shop', taken);
    expect(code).toMatch(LOCATION_CODE);
    expect(taken).not.toContain(code);
  });
});

describe('formatDeviceCode', () => {
  it('pads to two digits', () => {
    expect(formatDeviceCode(3)).toBe('D03');
    expect(formatDeviceCode(120)).toBe('D120');
  });
});
