import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { normalizeName } from './name-search.js';

const shared = JSON.parse(
  readFileSync(resolve(import.meta.dirname, '../../../../packages/name-search/cases.json'), 'utf8'),
) as { cases: { input: string; expected: string; why: string }[] };

describe('normalizeName (slice 3 spec §4.8)', () => {
  it.each(shared.cases)('$why: "$input"', ({ input, expected }) => {
    expect(normalizeName(input)).toBe(expected);
  });

  it('is stable: normalizing twice changes nothing', () => {
    for (const { input } of shared.cases) expect(normalizeName(normalizeName(input))).toBe(normalizeName(input));
  });
});
