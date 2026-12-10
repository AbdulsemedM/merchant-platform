/**
 * The rules for a product's units (slice 3 spec §4.2), checked before they are
 * written: one base unit with factor 1000 that stays the base, no unit left
 * out, and no two active units with the same name.
 */
import type { ProductUnit } from '../database/schema.js';
import type { UnitBody } from './catalog.schemas.js';
import { unprocessable } from './master-data.js';
import { normalizeName } from './name-search.js';

export const BASE_FACTOR = 1000;

export type UnitRule =
  | 'one_base_unit'
  | 'base_factor'
  | 'base_archived'
  | 'base_changed'
  | 'unit_missing'
  | 'duplicate_unit'
  | 'duplicate_id';

/** The first broken rule, or null. `existing` is empty for a new product. */
export function brokenUnitRule(units: readonly UnitBody[], existing: readonly ProductUnit[]): UnitRule | null {
  const ids = new Set(units.map((u) => u.id));
  if (ids.size !== units.length) return 'duplicate_id';

  const bases = units.filter((u) => u.isBase);
  if (bases.length !== 1) return 'one_base_unit';
  const [base] = bases;
  if (base.factorMilli !== BASE_FACTOR) return 'base_factor';
  if (base.archived) return 'base_archived';

  if (existing.length > 0) {
    if (existing.some((u) => !ids.has(u.id))) return 'unit_missing';
    // Changing the base unit would mean re-expressing every factor and every quantity (§4.2).
    const oldBase = existing.find((u) => u.isBase);
    if (oldBase && oldBase.id !== base.id) return 'base_changed';
  }

  const names = new Set<string>();
  for (const u of units) {
    if (u.archived) continue;
    const label = u.key ? `key:${u.key}` : `name:${normalizeName(u.name ?? '')}`;
    if (names.has(label)) return 'duplicate_unit';
    names.add(label);
  }
  return null;
}

export function assertUnitRules(units: readonly UnitBody[], existing: readonly ProductUnit[] = []) {
  const rule = brokenUnitRule(units, existing);
  if (rule) throw unprocessable('unit_rules', 'These units break a rule.', { rule });
}
