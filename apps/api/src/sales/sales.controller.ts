import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Query, Res, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { errorBody } from '../auth/auth.schemas.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness } from '../business/business-access.js';
import { SyncWrite } from '../sync/sync-write.decorator.js';
import { send, Write, type WriteRequest } from '../sync/write.js';
import {
  type CreateReturnBody,
  createReturnResponse,
  createReturnSchema,
  type CreateSaleBody,
  createSaleResponse,
  createSaleSchema,
  type ListSalesQuery,
  listSalesQuerySchema,
  listSalesResponse,
  saleResponse,
} from './sales.schemas.js';
import { SalesService } from './sales.service.js';

/** Sales and returns (slice 5 spec §7). Phones push them as commands; lists are read online. */
@ApiTags('sales')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed, device_revoked or permission_denied' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid')
export class SalesController {
  constructor(private readonly sales: SalesService) {}

  /** A completed sale. Needs `sales.create` at the location, `sales.discount` for a discount or a changed price, and `sales.credit` to leave some unpaid. */
  @Post('sales')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: createSaleResponse })
  @ApiResponse({ status: 200, standardSchema: createSaleResponse, description: 'The id already existed (a retry)' })
  @ApiResponse({ status: 202, description: 'Quarantined for owner review: actor_deactivated or permission_denied' })
  @ApiResponse({
    status: 422,
    standardSchema: errorBody,
    description:
      'sale_math, payments_mismatch, customer_not_found, credit_without_customer, location_not_found, price_level_not_found, product_not_found, unit_not_found, unit_factor, quantity_precision or quantity_too_large',
  })
  async sell(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createSaleSchema }) body: CreateSaleBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.sales.sell(business, body, write));
  }

  /** Goods given back. Needs `sales.return` at the sale's location. */
  @Post('sale-returns')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: createReturnResponse })
  @ApiResponse({ status: 200, standardSchema: createReturnResponse, description: 'The id already existed (a retry)' })
  @ApiResponse({
    status: 202,
    description: 'Quarantined for owner review: actor_deactivated, permission_denied, return_exceeds_sale or sale_quarantined',
  })
  @ApiResponse({
    status: 422,
    standardSchema: errorBody,
    description: 'sale_not_found, sale_line_not_found, location_mismatch, sale_math, payments_mismatch, credit_without_customer or quantity_precision',
  })
  async giveBack(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createReturnSchema }) body: CreateReturnBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.sales.giveBack(business, body, write));
  }

  /** Sales at a location, newest first: everyone's with `reports.location`, else one's own. */
  @Get('sales')
  @ApiResponse({ status: 200, standardSchema: listSalesResponse })
  list(@CurrentBusiness() business: BusinessRequest, @Query({ schema: listSalesQuerySchema }) query: ListSalesQuery) {
    return this.sales.list(business, query);
  }

  /** A sale with its lines, payments and returns. */
  @Get('sales/:id')
  @ApiResponse({ status: 200, standardSchema: saleResponse })
  @ApiResponse({ status: 404, standardSchema: errorBody, description: 'sale_not_found' })
  get(@CurrentBusiness() business: BusinessRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.sales.get(business, id);
  }
}
