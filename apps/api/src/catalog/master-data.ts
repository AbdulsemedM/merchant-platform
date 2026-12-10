/**
 * What every catalog write shares (slice 3 spec §7): the base-version check,
 * the answer with its `ETag`, the feed row, and the derived price id.
 */
import { HttpStatus } from '@nestjs/common';
import { v5 } from 'uuid';
import { versionConflict } from '../business/locations.service.js';
import { AppError } from '../common/app-error.js';
import { etag, type FeedEntry, type WriteResult } from '../sync/write.js';

/** Feed entity names, as phones pull them (`/sync/<entity>/changes`). */
export const CATALOG_ENTITIES = ['products', 'prices', 'categories', 'price-levels'] as const;
export type CatalogEntity = (typeof CATALOG_ENTITIES)[number];

/** A stale `If-Match` is a 412 with the current state, as everywhere in sync (slice 2 spec §4.9). */
export function checkBaseVersion(baseVersion: number | undefined, current: number, state: unknown) {
  if (baseVersion !== undefined && baseVersion !== current) throw versionConflict(current, state);
}

export const answer = <T>(status: number, body: T, version: number): WriteResult<T> => ({
  status,
  body,
  headers: { ETag: etag(version) },
});

export const catalogFeed = (entity: CatalogEntity, entityId: string, data: unknown, version: number, locationId: string | null = null): FeedEntry => ({
  entity,
  entityId,
  op: 'upsert',
  data,
  version,
  locationId,
});

export const unprocessable = (code: string, message: string, details?: Record<string, unknown>) =>
  new AppError(HttpStatus.UNPROCESSABLE_ENTITY, code, message, details);

/**
 * The namespace of price ids. Never change it: phones derive the same ids
 * (`price_id.dart`), and stored prices are keyed by them.
 */
export const PRICE_ID_NAMESPACE = '3f0d7c52-8a4e-4b9f-9d2a-6c1e5b7a9f04';

/**
 * A price's id, from its unit, level and location (slice 3 spec §4.5). Two
 * phones that set the same price offline get the same id, so the second one to
 * arrive is a version conflict rather than a duplicate.
 */
export function priceId(productUnitId: string, priceLevelId: string, locationId: string | null): string {
  return v5(`${productUnitId}/${priceLevelId}/${locationId ?? 'business'}`, PRICE_ID_NAMESPACE);
}
