/**
 * The arithmetic of a sale (slice 5 spec §4.2, §4.6): integer santim and
 * thousandths, each amount rounded half-up once (ADR 0002). The phone follows
 * the same rules; both are tested against `packages/sale-math/cases.json`.
 */

/** `n / d` rounded half-up, for `n >= 0` and `d > 0`. */
const halfUp = (n: bigint, d: bigint) => (2n * n + d) / (2n * d);
const min = (a: bigint, b: bigint) => (a < b ? a : b);

export interface SaleLineInput {
  /** Santim per unit sold. */
  priceSantim: number;
  /** Thousandths of the unit sold. */
  quantityMilli: number;
  /** Basis points: 15% is 1500. 0 when exempt or the business has no tax. */
  taxRateBp: number;
}

export interface LineAmounts {
  amountSantim: number;
  discountSantim: number;
  taxSantim: number;
  totalSantim: number;
}

export interface SaleAmounts {
  lines: LineAmounts[];
  taxSantim: number;
  totalSantim: number;
}

/**
 * `discount` over `amounts` in proportion, rounded down; the santim left over
 * go one each to the largest remainders, the earlier line first when equal.
 */
function spread(amounts: readonly bigint[], discount: bigint): bigint[] {
  const sum = amounts.reduce((a, b) => a + b, 0n);
  if (sum === 0n || discount === 0n) return amounts.map(() => 0n);
  const parts = amounts.map((a) => (a * discount) / sum);
  const remainders = amounts.map((a, i) => ({ i, rest: (a * discount) % sum }));
  remainders.sort((a, b) => (a.rest === b.rest ? a.i - b.i : a.rest > b.rest ? -1 : 1));
  const left = Number(discount - parts.reduce((a, b) => a + b, 0n));
  for (const { i } of remainders.slice(0, left)) parts[i] += 1n;
  return parts;
}

/** What each line and the sale come to; null when the discount is more than the lines. */
export function saleAmounts(sale: { lines: readonly SaleLineInput[]; discountSantim: number; taxIncluded: boolean }): SaleAmounts | null {
  const amounts = sale.lines.map((l) => halfUp(BigInt(l.priceSantim) * BigInt(l.quantityMilli), 1000n));
  const discount = BigInt(sale.discountSantim);
  if (discount > amounts.reduce((a, b) => a + b, 0n)) return null;
  const discounts = spread(amounts, discount);
  let tax = 0n;
  let total = 0n;
  const lines = sale.lines.map((l, i) => {
    const net = amounts[i] - discounts[i];
    const rate = BigInt(l.taxRateBp);
    const lineTax = halfUp(net * rate, sale.taxIncluded ? 10_000n + rate : 10_000n);
    const lineTotal = sale.taxIncluded ? net : net + lineTax;
    tax += lineTax;
    total += lineTotal;
    return {
      amountSantim: Number(amounts[i]),
      discountSantim: Number(discounts[i]),
      taxSantim: Number(lineTax),
      totalSantim: Number(lineTotal),
    };
  });
  return { lines, taxSantim: Number(tax), totalSantim: Number(total) };
}

/** What was given back, or can be: a quantity of a line, its money and the tax in it. */
export interface ReturnPart {
  quantityMilli: number;
  totalSantim: number;
  taxSantim: number;
}

/**
 * What returning `quantityMilli` of a line gives back (§4.6), after `returned`:
 * its share, never more than is left; the last part is exactly what is left.
 */
export function returnAmounts(sold: ReturnPart, returned: ReturnPart, quantityMilli: number): { totalSantim: number; taxSantim: number } {
  const last = returned.quantityMilli + quantityMilli >= sold.quantityMilli;
  const share = (whole: number, before: number) => {
    const left = whole - before;
    if (last) return left;
    return Number(min(halfUp(BigInt(whole) * BigInt(quantityMilli), BigInt(sold.quantityMilli)), BigInt(left)));
  };
  return { totalSantim: share(sold.totalSantim, returned.totalSantim), taxSantim: share(sold.taxSantim, returned.taxSantim) };
}

/**
 * Whether `amount` is a right answer for returning `quantityMilli` of a line
 * with `whole` paid. A phone that hadn't heard of another phone's return
 * rounds its share a little differently: half a santim per return before it.
 */
export function isReturnShare(amount: number, whole: number, soldMilli: number, quantityMilli: number, returnsBefore: number): boolean {
  const share = Number(halfUp(BigInt(whole) * BigInt(quantityMilli), BigInt(soldMilli)));
  return Math.abs(amount - share) <= Math.floor((returnsBefore + 1) / 2);
}
