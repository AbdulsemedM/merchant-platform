import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { isReturnShare, type LineAmounts, returnAmounts, type ReturnPart, saleAmounts, type SaleLineInput } from './sale-math.js';

const cases = JSON.parse(readFileSync(resolve(import.meta.dirname, '../../../../packages/sale-math/cases.json'), 'utf8')) as {
  sales: {
    name: string;
    taxIncluded: boolean;
    discountSantim: number;
    lines: (SaleLineInput & LineAmounts)[];
    taxSantim: number;
    totalSantim: number;
  }[];
  returns: { name: string; soldMilli: number; totalSantim: number; taxSantim: number; parts: ReturnPart[] }[];
};

describe('saleAmounts, against the cases shared with the phone', () => {
  it.each(cases.sales)('$name', (c) => {
    const result = saleAmounts(c);
    expect(result?.lines).toEqual(
      c.lines.map(({ amountSantim, discountSantim, taxSantim, totalSantim }) => ({ amountSantim, discountSantim, taxSantim, totalSantim })),
    );
    expect(result).toMatchObject({ taxSantim: c.taxSantim, totalSantim: c.totalSantim });
  });

  it('refuses a discount larger than the sale', () => {
    expect(saleAmounts({ taxIncluded: true, discountSantim: 101, lines: [{ priceSantim: 100, quantityMilli: 1000, taxRateBp: 0 }] })).toBeNull();
  });
});

describe('returnAmounts, against the cases shared with the phone', () => {
  it.each(cases.returns)('$name', (c) => {
    const sold = { quantityMilli: c.soldMilli, totalSantim: c.totalSantim, taxSantim: c.taxSantim };
    const returned = { quantityMilli: 0, totalSantim: 0, taxSantim: 0 };
    for (const [i, part] of c.parts.entries()) {
      expect(returnAmounts(sold, returned, part.quantityMilli)).toEqual({ totalSantim: part.totalSantim, taxSantim: part.taxSantim });
      expect(isReturnShare(part.totalSantim, c.totalSantim, c.soldMilli, part.quantityMilli, i)).toBe(true);
      returned.quantityMilli += part.quantityMilli;
      returned.totalSantim += part.totalSantim;
      returned.taxSantim += part.taxSantim;
    }
  });

  it('allows for a return the phone had not heard of, and nothing more', () => {
    // 1000 paid for 3; another phone returned 1 (333). This one returns 2, as if nothing came before: 667.
    expect(isReturnShare(667, 1000, 3000, 2000, 0)).toBe(true);
    expect(isReturnShare(668, 1000, 3000, 2000, 0)).toBe(false);
    expect(isReturnShare(668, 1000, 3000, 2000, 1)).toBe(true);
    expect(isReturnShare(669, 1000, 3000, 2000, 1)).toBe(false);
  });
});
