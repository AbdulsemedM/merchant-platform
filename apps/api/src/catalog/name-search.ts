/**
 * Normalizes a name for matching (slice 3 spec §4.8): letters that Amharic
 * writers use interchangeably for one sound are folded together, Latin text
 * loses case and accents, and punctuation becomes single spaces.
 *
 * The app has the same function (`name_search.dart`). Both are tested against
 * `packages/name-search/cases.json`, so they can't drift apart.
 */

/** Ethiopic rows (8 code points each, one per vowel form) that fold into another row. */
const ROW_FOLDS = new Map<number, number>([
  [0x1210, 0x1200], // ሐ → ሀ
  [0x1280, 0x1200], // ኀ → ሀ
  [0x1220, 0x1230], // ሠ → ሰ
  [0x12d0, 0x12a0], // ዐ → አ
  [0x1340, 0x1338], // ፀ → ጸ
]);

/** Rows whose first and fourth forms are the same sound (ሀ/ሃ, አ/ኣ). */
const FIRST_IS_FOURTH = new Set([0x1200, 0x12a0]);

function foldEthiopic(code: number): number {
  if (code < 0x1200 || code > 0x137f) return code;
  let row = code & ~7;
  let form = code & 7;
  row = ROW_FOLDS.get(row) ?? row;
  if (FIRST_IS_FOURTH.has(row) && form === 3) form = 0;
  return row + form;
}

export function normalizeName(name: string): string {
  const latin = name
    .normalize('NFKD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase();
  let folded = '';
  for (const ch of latin) folded += String.fromCodePoint(foldEthiopic(ch.codePointAt(0)!));
  return folded
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .trim();
}
