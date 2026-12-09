import { Controller, Get, Param, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { errorBody } from '../auth/auth.schemas.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness } from '../business/business-access.js';
import { PullService, SYNCED_ENTITIES, type SyncedEntity } from './pull.service.js';

const pullQuery = z.strictObject({
  cursor: z.string().max(64).optional(),
  limit: z.coerce.number().int().min(1).max(500).default(100),
});
type PullQuery = z.infer<typeof pullQuery>;

export const pullPageResponse = z.object({
  changes: z.array(
    z.object({
      entityId: z.uuid(),
      type: z.enum(['upsert', 'delete']),
      /** The entity as its own endpoints answer it; null for a delete. */
      data: z.unknown(),
      version: z.string().nullable(),
    }),
  ),
  nextCursor: z.string(),
  hasMore: z.boolean(),
});

export const syncStatusResponse = z.object({
  feedSeq: z.number().int(),
  /** Commands waiting for owner review; null for everyone else. */
  quarantined: z.number().int().nullable(),
});

/** What phones pull (slice 2 spec §7). */
@ApiTags('sync')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed or device_revoked' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid/sync')
export class SyncController {
  constructor(private readonly pulls: PullService) {}

  @Get('status')
  @ApiResponse({ status: 200, standardSchema: syncStatusResponse })
  status(@CurrentBusiness() business: BusinessRequest) {
    return this.pulls.status(business);
  }

  /** Changes after `cursor`, oldest first, filtered to what this phone may see. */
  @Get(':entity/changes')
  @ApiResponse({ status: 200, standardSchema: pullPageResponse })
  @ApiResponse({ status: 410, standardSchema: errorBody, description: 'cursor_expired: start over without a cursor' })
  changes(
    @CurrentBusiness() business: BusinessRequest,
    @Param('entity', { schema: z.enum(SYNCED_ENTITIES) }) entity: SyncedEntity,
    @Query({ schema: pullQuery }) query: PullQuery,
  ) {
    return this.pulls.pull(business, entity, query.cursor, query.limit);
  }
}
