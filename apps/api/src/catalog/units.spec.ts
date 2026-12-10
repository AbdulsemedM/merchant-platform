import type { ProductUnit } from '../database/schema.js';
import type { UnitBody } from './catalog.schemas.js';
import { brokenUnitRule } from './units.js';

const unit = (over: Partial<UnitBody>): UnitBody => ({
  id: crypto.randomUUID(),
  key: 'bottle',
  name: null,
  factorMilli: 1000,
  isBase: false,
  sort: 0,
  archived: false,
  ...over,
});

const stored = (u: UnitBody): ProductUnit => ({
  id: u.id,
  businessId: 'b',
  productId: 'p',
  unitKey: u.key ?? null,
  name: u.name ?? null,
  factorMilli: u.factorMilli,
  isBase: u.isBase,
  sort: u.sort,
  archivedAt: null,
});

describe('unit rules (slice 3 spec §4.2)', () => {
  const bottle = unit({ isBase: true });
  const carton = unit({ key: 'carton', factorMilli: 12_000 });

  it('accepts a base unit and a carton of 12', () => {
    expect(brokenUnitRule([bottle, carton], [])).toBeNull();
  });

  it('accepts half a kilogram when the base is kg', () => {
    expect(brokenUnitRule([unit({ key: 'kg', isBase: true }), unit({ key: null, name: 'ግማሽ ኪሎ', factorMilli: 500 })], [])).toBeNull();
  });

  it('needs exactly one base unit, with factor 1000, not archived', () => {
    expect(brokenUnitRule([carton], [])).toBe('one_base_unit');
    expect(brokenUnitRule([bottle, unit({ key: 'carton', isBase: true })], [])).toBe('one_base_unit');
    expect(brokenUnitRule([unit({ isBase: true, factorMilli: 12_000 })], [])).toBe('base_factor');
    expect(brokenUnitRule([unit({ isBase: true, archived: true })], [])).toBe('base_archived');
  });

  it('refuses two active units with the same name, folded as search folds them', () => {
    expect(brokenUnitRule([bottle, unit({ key: 'bottle', factorMilli: 6000 })], [])).toBe('duplicate_unit');
    const a = unit({ key: null, name: 'ሣጥን', factorMilli: 6000 });
    const b = unit({ key: null, name: 'ሳጥን', factorMilli: 24_000 });
    expect(brokenUnitRule([bottle, a, b], [])).toBe('duplicate_unit');
    expect(brokenUnitRule([bottle, a, { ...b, archived: true }], [])).toBeNull();
  });

  it('keeps every existing unit and the same base unit on an edit', () => {
    const existing = [stored(bottle), stored(carton)];
    expect(brokenUnitRule([bottle, { ...carton, factorMilli: 24_000 }], existing)).toBeNull();
    expect(brokenUnitRule([bottle], existing)).toBe('unit_missing');
    expect(brokenUnitRule([{ ...bottle, isBase: false, factorMilli: 83 }, { ...carton, isBase: true, factorMilli: 1000 }], existing)).toBe('base_changed');
  });

  it('refuses the same unit id twice', () => {
    expect(brokenUnitRule([bottle, { ...bottle, isBase: false }], [])).toBe('duplicate_id');
  });
});
