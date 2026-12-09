import { fingerprint } from './pull.service.js';
import { canonicalJson, etag, parseIfMatch } from './write.js';

describe('canonicalJson', () => {
  it('sorts keys at every level, so the same body always hashes the same', () => {
    expect(canonicalJson({ b: 1, a: { d: [2, { y: 1, x: 2 }], c: null } })).toBe('{"a":{"c":null,"d":[2,{"x":2,"y":1}]},"b":1}');
    expect(canonicalJson({ a: 1, b: 2 })).toBe(canonicalJson({ b: 2, a: 1 }));
  });

  it('leaves out undefined fields, as JSON does', () => {
    expect(canonicalJson({ a: undefined, b: 'x' })).toBe('{"b":"x"}');
  });
});

describe('parseIfMatch', () => {
  it('reads quoted, weak and bare versions', () => {
    expect(parseIfMatch('"3"')).toBe(3);
    expect(parseIfMatch('W/"12"')).toBe(12);
    expect(parseIfMatch(' 7 ')).toBe(7);
    expect(parseIfMatch(undefined)).toBeUndefined();
  });

  it('refuses what it cannot read instead of ignoring it', () => {
    expect(() => parseIfMatch('*')).toThrow();
    expect(() => parseIfMatch('"abc"')).toThrow();
  });

  it('round-trips with etag', () => {
    expect(parseIfMatch(etag(42))).toBe(42);
  });
});

describe('fingerprint', () => {
  it('depends on the locations a phone may see, not their order', () => {
    expect(fingerprint({ all: false, locationIds: ['a', 'b'] })).toMatch(/^[0-9a-f]{12}$/);
    expect(fingerprint({ all: false, locationIds: ['a', 'b'] })).not.toBe(fingerprint({ all: false, locationIds: ['a'] }));
    expect(fingerprint({ all: true })).not.toBe(fingerprint({ all: false, locationIds: [] }));
  });
});
