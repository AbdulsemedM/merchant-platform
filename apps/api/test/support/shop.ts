import type { INestApplication } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { v7 as uuid } from 'uuid';
import { priceId } from '../../src/catalog/master-data.js';
import { returnAmounts, saleAmounts } from '../../src/sales/sale-math.js';
import { balanceId } from '../../src/stock/ledger.js';
import { type FakeMailer, randomPhone, type Session, signUp } from '../helpers.js';

export const at = '2026-12-24T09:00:00.000Z';

export interface Line {
  id: string;
  productId: string;
  quantityMilli: number;
  totalSantim: number;
  taxSantim: number;
}

export type Shop = Awaited<ReturnType<ReturnType<typeof shopHelpers>['shopWithOil']>>;

/** A shop with something to sell, its people, and what phones send for sales and returns. */
export function shopHelpers(app: () => INestApplication<App>, mailer: FakeMailer) {
  /** An owner, a shop, and cooking oil: 95 birr a bottle, 1,080 a carton of 12; 100 bottles in stock. */
  async function shopWithOil() {
    const owner = await signUp(app(), mailer);
    await owner.patch('/me', { name: 'Almaz', phone: randomPhone() }).expect(200);
    const [businessId, shopId, productId, bottle, carton] = [uuid(), uuid(), uuid(), uuid(), uuid()];
    await owner
      .post('/businesses', { id: businessId, name: 'Almaz Trading', type: 'wholesale', firstLocation: { id: shopId, name: 'Merkato shop' } })
      .expect(201);
    const base = `/businesses/${businessId}`;
    await owner
      .post(`${base}/products`, {
        id: productId,
        name: 'ዘይት 1 ሊትር',
        units: [
          { id: bottle, key: 'bottle', factorMilli: 1000, isBase: true },
          { id: carton, key: 'carton', factorMilli: 12_000, isBase: false, sort: 1 },
        ],
      })
      .expect(201);
    const levels = await owner.get(`${base}/sync/price-levels/changes`).expect(200);
    const levelId = levels.body.changes.find((c: { data: { key: string } }) => c.data.key === 'retail').entityId as string;
    await setPrice(owner, base, bottle, levelId, 9_500);
    await setPrice(owner, base, carton, levelId, 108_000);
    await owner
      .post(`${base}/stock/movements`, {
        id: uuid(),
        locationId: shopId,
        productId,
        kind: 'opening',
        productUnitId: bottle,
        factorMilli: 1000,
        enteredMilli: 100_000,
        occurredAt: at,
      })
      .expect(201);
    return { owner, businessId, shopId, base, productId, bottle, carton, levelId };
  }
  const setPrice = (person: Session, base: string, productUnitId: string, priceLevelId: string, priceSantim: number) =>
    person.put(`${base}/prices/${priceId(productUnitId, priceLevelId, null)}`, { productUnitId, priceLevelId, locationId: null, priceSantim });

  /** Invites someone, who signs in on a phone of their own, or on `deviceId`. */
  async function join(owner: Session, base: string, body: object, deviceId?: string) {
    const email = `staff-${uuid()}@example.com`;
    const invite = await owner.post(`${base}/members`, { id: uuid(), email, name: 'Staff', ...body }).expect(201);
    const person = await signUp(app(), mailer, email, deviceId);
    await person.patch('/me', { name: 'Kebede', phone: randomPhone() }).expect(200);
    await person.post(`/invitations/${invite.body.id}/accept`).expect(200);
    return { person, memberId: invite.body.id as string };
  }

  let counter = 0;
  const nextNumber = (device = 'D01') => `ME-${device}-${String(++counter).padStart(6, '0')}`;

  /** What a phone sends for a completed sale: its amounts worked out, paid in cash. */
  function sale(
    shop: Shop,
    lines: { unit?: 'bottle' | 'carton'; quantityMilli: number; priceSantim?: number; listPriceSantim?: number | null; taxRateBp?: number }[],
    over: { discountSantim?: number; taxIncluded?: boolean; taxName?: string | null } & Record<string, unknown> = {},
  ) {
    const { discountSantim = 0, taxIncluded = true, taxName = null, ...rest } = over;
    const full = lines.map((l) => {
      const unit = l.unit ?? 'bottle';
      const list = l.listPriceSantim === undefined ? (unit === 'bottle' ? 9_500 : 108_000) : l.listPriceSantim;
      return {
        id: uuid(),
        productId: shop.productId,
        productName: 'ዘይት 1 ሊትር',
        productUnitId: shop[unit],
        unitKey: unit as string,
        unitName: null,
        factorMilli: unit === 'bottle' ? 1000 : 12_000,
        quantityMilli: l.quantityMilli,
        listPriceSantim: list,
        priceSantim: l.priceSantim ?? list ?? 0,
        taxRateBp: l.taxRateBp ?? 0,
      };
    });
    const amounts = saleAmounts({ lines: full, discountSantim, taxIncluded })!;
    return {
      id: uuid(),
      locationId: shop.shopId,
      number: nextNumber(),
      priceLevelId: shop.levelId,
      taxName,
      taxIncluded,
      discountSantim,
      taxSantim: amounts.taxSantim,
      totalSantim: amounts.totalSantim,
      lines: full.map((l, i) => ({ ...l, ...amounts.lines[i] })),
      payments: [{ id: uuid(), method: 'cash', amountSantim: amounts.totalSantim, tenderedSantim: amounts.totalSantim }] as object[],
      occurredAt: at,
      ...rest,
    };
  }

  /** What a phone sends for a return, `before` being what it knows was returned of the line. */
  function giveBack(
    sold: { id: string; locationId: string },
    line: Line,
    quantityMilli: number,
    before = { quantityMilli: 0, totalSantim: 0, taxSantim: 0 },
    over: object = {},
  ) {
    const amounts = returnAmounts(line, before, quantityMilli);
    return {
      id: uuid(),
      saleId: sold.id,
      locationId: sold.locationId,
      number: nextNumber(),
      reason: 'Wrong size',
      ...amounts,
      lines: [{ id: uuid(), saleLineId: line.id, quantityMilli, restock: true, ...amounts }],
      payments: amounts.totalSantim ? [{ id: uuid(), method: 'cash', amountSantim: amounts.totalSantim }] : [],
      occurredAt: at,
      ...over,
    };
  }

  async function stockOf(shop: Shop) {
    const page = await shop.owner.get(`${shop.base}/sync/stock-balances/changes?limit=500`).expect(200);
    return page.body.changes.findLast((c: { entityId: string }) => c.entityId === balanceId(shop.shopId, shop.productId))?.data.quantityMilli as number;
  }

  return { shopWithOil, setPrice, join, nextNumber, sale, giveBack, stockOf };
}
