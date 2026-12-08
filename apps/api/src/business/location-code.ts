/** Location codes: 2–4 upper-case letters/digits, unique per business (slice 1 spec §4.6). */
export const LOCATION_CODE = /^[A-Z0-9]{2,4}$/;

/**
 * Suggests a free code from a location's name: its first two Latin letters or
 * digits plus a number ("Merkato shop" → "ME1", then "ME2"…). Names with no
 * Latin letters (e.g. Amharic) start from "LO" for location, or "WH" for a
 * warehouse.
 */
export function suggestLocationCode(name: string, kind: 'shop' | 'warehouse', taken: Iterable<string>): string {
  const used = new Set(taken);
  const latin = name.toUpperCase().replace(/[^A-Z0-9]/g, '');
  const prefix = latin.length >= 2 ? latin.slice(0, 2) : kind === 'warehouse' ? 'WH' : 'LO';
  for (let n = 1; n <= 99; n++) {
    const code = `${prefix}${n}`;
    if (!used.has(code)) return code;
  }
  for (let n = 1; n < 10_000; n++) {
    const code = `L${String(n).padStart(3, '0')}`;
    if (!used.has(code)) return code;
  }
  throw new Error('No free location code');
}

/** `D01`, `D02`… as shown in transaction numbers (`MK1-D03-000123`). */
export const formatDeviceCode = (code: number) => `D${String(code).padStart(2, '0')}`;
