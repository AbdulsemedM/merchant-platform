import { Body, Controller, Param, Patch, Post, Put, Res, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { z } from 'zod';
import { errorBody } from '../auth/auth.schemas.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness, RequirePermission } from '../business/business-access.js';
import { SyncWrite } from '../sync/sync-write.decorator.js';
import { send, Write, type WriteRequest } from '../sync/write.js';
import {
  categoryResponse,
  type CreateCategoryBody,
  createCategorySchema,
  type CreatePriceLevelBody,
  createPriceLevelSchema,
  type CreateProductBody,
  createProductSchema,
  priceLevelResponse,
  priceResponse,
  productResponse,
  type PutPriceBody,
  putPriceSchema,
  type UpdateCategoryBody,
  updateCategorySchema,
  type UpdatePriceLevelBody,
  updatePriceLevelSchema,
  type UpdateProductBody,
  updateProductSchema,
} from './catalog.schemas.js';
import { ListsService } from './lists.service.js';
import { PricesService } from './prices.service.js';
import { ProductsService } from './products.service.js';

const id = z.uuid();
const stale = { status: 412, standardSchema: errorBody, description: 'version_conflict (details.current holds the current state)' } as const;

/**
 * The catalog (slice 3 spec §7). Phones write through these with sync and
 * read through `/sync/<entity>/changes`.
 */
@ApiTags('catalog')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed, device_revoked or permission_denied' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid')
export class CatalogController {
  constructor(
    private readonly products: ProductsService,
    private readonly prices: PricesService,
    private readonly lists: ListsService,
  ) {}

  // ---- Products ----

  @Post('products')
  @RequirePermission('products.manage')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: productResponse })
  @ApiResponse({ status: 200, standardSchema: productResponse, description: 'The id already existed (a retry)' })
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'unit_rules (details.rule), product_code_taken, category_not_found or id_conflict' })
  async createProduct(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createProductSchema }) body: CreateProductBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.products.create(business, body, write));
  }

  @Patch('products/:productId')
  @RequirePermission('products.manage')
  @SyncWrite()
  @ApiResponse({ status: 200, standardSchema: productResponse })
  @ApiResponse(stale)
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'unit_rules (details.rule), product_code_taken or category_not_found' })
  async updateProduct(
    @CurrentBusiness() business: BusinessRequest,
    @Param('productId', { schema: id }) productId: string,
    @Body({ schema: updateProductSchema }) body: UpdateProductBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.products.update(business, productId, body, write));
  }

  // ---- Prices ----

  /** Sets or clears one price. `If-Match: 0` means the phone knew of no price yet. */
  @Put('prices/:priceId')
  @RequirePermission('prices.change')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: priceResponse })
  @ApiResponse({ status: 200, standardSchema: priceResponse })
  @ApiResponse(stale)
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'price_id_mismatch, unit_not_found, price_level_not_found or location_not_found' })
  async putPrice(
    @CurrentBusiness() business: BusinessRequest,
    @Param('priceId', { schema: id }) priceId: string,
    @Body({ schema: putPriceSchema }) body: PutPriceBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.prices.put(business, priceId, body, write));
  }

  // ---- Categories ----

  @Post('categories')
  @RequirePermission('products.manage')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: categoryResponse })
  @ApiResponse({ status: 200, standardSchema: categoryResponse, description: 'The id already existed (a retry)' })
  async createCategory(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createCategorySchema }) body: CreateCategoryBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.lists.createCategory(business, body, write));
  }

  @Patch('categories/:categoryId')
  @RequirePermission('products.manage')
  @SyncWrite()
  @ApiResponse({ status: 200, standardSchema: categoryResponse })
  @ApiResponse(stale)
  async updateCategory(
    @CurrentBusiness() business: BusinessRequest,
    @Param('categoryId', { schema: id }) categoryId: string,
    @Body({ schema: updateCategorySchema }) body: UpdateCategoryBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.lists.updateCategory(business, categoryId, body, write));
  }

  // ---- Price levels ----

  @Post('price-levels')
  @RequirePermission('business.owner')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: priceLevelResponse })
  @ApiResponse({ status: 200, standardSchema: priceLevelResponse, description: 'The id already existed (a retry)' })
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'price_level_limit (details.max)' })
  async createPriceLevel(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createPriceLevelSchema }) body: CreatePriceLevelBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.lists.createPriceLevel(business, body, write));
  }

  @Patch('price-levels/:levelId')
  @RequirePermission('business.owner')
  @SyncWrite()
  @ApiResponse({ status: 200, standardSchema: priceLevelResponse })
  @ApiResponse(stale)
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'last_price_level or price_level_limit' })
  async updatePriceLevel(
    @CurrentBusiness() business: BusinessRequest,
    @Param('levelId', { schema: id }) levelId: string,
    @Body({ schema: updatePriceLevelSchema }) body: UpdatePriceLevelBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.lists.updatePriceLevel(business, levelId, body, write));
  }
}
