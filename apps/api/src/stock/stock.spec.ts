import { balanceId, countMovementId, toBaseMilli } from './stock.service.js';

describe('toBaseMilli', () => {
  it('converts what was typed into thousandths of the base unit', () => {
    expect(toBaseMilli(2000, 12_000)).toBe(24_000); // 2 cartons of 12
    expect(toBaseMilli(2500, 12_000)).toBe(30_000); // 2.5 cartons
    expect(toBaseMilli(500, 1000)).toBe(500); // half a bottle
    expect(toBaseMilli(1, 12_000)).toBe(12); // a thousandth of a carton
  });

  it('refuses what is finer than a thousandth of the base unit, and never rounds', () => {
    expect(() => toBaseMilli(1, 1)).toThrow(expect.objectContaining({ response: expect.objectContaining({ code: 'quantity_precision' }) }));
    expect(() => toBaseMilli(1, 1500)).toThrow();
  });

  it('refuses a result JSON cannot carry exactly', () => {
    expect(() => toBaseMilli(1_000_000_000_000, 1_000_000_000)).toThrow(
      expect.objectContaining({ response: expect.objectContaining({ code: 'quantity_too_large' }) }),
    );
  });
});

describe('derived ids', () => {
  const location = '0193d8a0-0000-7000-8000-000000000001';
  const product = '0193d8a0-0000-7000-8000-000000000002';

  it('gives a balance the same id everywhere', () => {
    expect(balanceId(location, product)).toBe(balanceId(location, product));
    expect(balanceId(location, product)).not.toBe(balanceId(product, location));
  });

  it('gives a count line the same movement id on every retry', () => {
    expect(countMovementId(location, product)).toBe(countMovementId(location, product));
    expect(countMovementId(location, product)).not.toBe(balanceId(location, product));
  });
});
