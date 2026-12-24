import { Body, Controller, Get, Post, Query, Res, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { errorBody } from '../auth/auth.schemas.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness } from '../business/business-access.js';
import { SyncWrite } from '../sync/sync-write.decorator.js';
import { send, Write, type WriteRequest } from '../sync/write.js';
import {
  type CreateCountBody,
  createCountResponse,
  createCountSchema,
  type CreateMovementBody,
  createMovementResponse,
  createMovementSchema,
  historyQuerySchema,
  type HistoryQuery,
  historyResponse,
} from './stock.schemas.js';
import { StockService } from './stock.service.js';

const quarantined = {
  status: 202,
  description: 'Quarantined for owner review: the actor was deactivated or lacks the permission at this location (slice 2 spec §4.3)',
} as const;

/**
 * The stock ledger (slice 4 spec §7). Phones push movements and counts as
 * commands and pull balances through `/sync/stock-balances/changes`.
 */
@ApiTags('stock')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed, device_revoked or permission_denied' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid/stock')
export class StockController {
  constructor(private readonly stock: StockService) {}

  /** Opening stock or an adjustment. Needs `stock.adjust` at the location. */
  @Post('movements')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: createMovementResponse })
  @ApiResponse({ status: 200, standardSchema: createMovementResponse, description: 'The id already existed (a retry)' })
  @ApiResponse(quarantined)
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'opening_exists' })
  @ApiResponse({
    status: 422,
    standardSchema: errorBody,
    description: 'location_not_found, product_not_found, product_archived, unit_not_found, unit_factor, quantity_precision or quantity_too_large',
  })
  async move(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createMovementSchema }) body: CreateMovementBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.stock.move(business, body, write));
  }

  /** A finished count. Needs `stock.count` at the location. */
  @Post('counts')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: createCountResponse })
  @ApiResponse({ status: 200, standardSchema: createCountResponse, description: 'The id already existed (a retry)' })
  @ApiResponse(quarantined)
  @ApiResponse({
    status: 422,
    standardSchema: errorBody,
    description: 'location_not_found, product_not_found, unit_not_found, unit_factor, duplicate_product, quantity_precision or quantity_too_large',
  })
  async count(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createCountSchema }) body: CreateCountBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.stock.count(business, body, write));
  }

  /** A product's movements at a location, newest first, 50 at a time. Needs `stock.view` there. */
  @Get('movements')
  @ApiResponse({ status: 200, standardSchema: historyResponse })
  history(@CurrentBusiness() business: BusinessRequest, @Query({ schema: historyQuerySchema }) query: HistoryQuery) {
    return this.stock.history(business, query);
  }
}
