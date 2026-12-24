import { Body, Controller, Get, HttpCode, Param, ParseUUIDPipe, Patch, Post, Query, Res, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { errorBody } from '../auth/auth.schemas.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness, RequirePermission } from '../business/business-access.js';
import { SyncWrite } from '../sync/sync-write.decorator.js';
import { send, Write, type WriteRequest } from '../sync/write.js';
import {
  type CancelPaymentBody,
  cancelPaymentSchema,
  type CreateCustomerBody,
  type CreateCustomerEntryBody,
  createCustomerEntryResponse,
  createCustomerEntrySchema,
  type CreateCustomerPaymentBody,
  createCustomerPaymentResponse,
  createCustomerPaymentSchema,
  createCustomerSchema,
  customerResponse,
  type ListEntriesQuery,
  listEntriesQuerySchema,
  listEntriesResponse,
  type UpdateCustomerBody,
  updateCustomerSchema,
} from './customers.schemas.js';
import { CustomersService } from './customers.service.js';

const held = { status: 202, description: 'Quarantined for owner review: actor_deactivated or permission_denied' } as const;

/** Customers and what they owe (slice 6 spec §7). Phones pull customers and balances through `/sync`. */
@ApiTags('customers')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed, device_revoked or permission_denied' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid')
export class CustomersController {
  constructor(private readonly customers: CustomersService) {}

  /** Adds a customer. Any member may, also one deactivated while offline: a sale can be waiting for it (§4.1). */
  @Post('customers')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: customerResponse })
  @ApiResponse({ status: 200, standardSchema: customerResponse, description: 'The id already existed (a retry)' })
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'id_conflict' })
  async create(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createCustomerSchema }) body: CreateCustomerBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.customers.create(business, body, write));
  }

  /** Changes the details sent and leaves the others. */
  @Patch('customers/:id')
  @RequirePermission('customers.manage')
  @SyncWrite()
  @ApiResponse({ status: 200, standardSchema: customerResponse })
  @ApiResponse({ status: 404, standardSchema: errorBody, description: 'customer_not_found' })
  @ApiResponse({ status: 412, standardSchema: errorBody, description: 'version_conflict (details.current holds the current state)' })
  async update(
    @CurrentBusiness() business: BusinessRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body({ schema: updateCustomerSchema }) body: UpdateCustomerBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.customers.update(business, id, body, write));
  }

  /** What changed a customer's debt, newest first. For people who may see customers (§5). */
  @Get('customers/:id/entries')
  @ApiResponse({ status: 200, standardSchema: listEntriesResponse })
  @ApiResponse({ status: 404, standardSchema: errorBody, description: 'customer_not_found or entry_not_found' })
  entries(
    @CurrentBusiness() business: BusinessRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Query({ schema: listEntriesQuerySchema }) query: ListEntriesQuery,
  ) {
    return this.customers.entries(business, id, query);
  }

  /** Money received towards a debt. Needs `payments.customer_collect` at the location. */
  @Post('customer-payments')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: createCustomerPaymentResponse })
  @ApiResponse({ status: 200, standardSchema: createCustomerPaymentResponse, description: 'The id already existed (a retry)' })
  @ApiResponse(held)
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'payments_mismatch, customer_not_found or location_not_found' })
  async receive(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createCustomerPaymentSchema }) body: CreateCustomerPaymentBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.customers.receive(business, body, write));
  }

  /** Cancels a payment recorded by mistake. Needs `customers.manage` at its location. Online only. */
  @Post('customer-payments/:id/cancel')
  @HttpCode(200)
  @ApiResponse({ status: 200, standardSchema: createCustomerEntryResponse })
  @ApiResponse({ status: 404, standardSchema: errorBody, description: 'payment_not_found' })
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'already_cancelled' })
  cancel(
    @CurrentBusiness() business: BusinessRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body({ schema: cancelPaymentSchema }) body: CancelPaymentBody,
  ) {
    return this.customers.cancelPayment(business, id, body);
  }

  /** What a customer owed before, or a correction. Needs `customers.manage` at the location. */
  @Post('customer-entries')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: createCustomerEntryResponse })
  @ApiResponse({ status: 200, standardSchema: createCustomerEntryResponse, description: 'The id already existed (a retry)' })
  @ApiResponse(held)
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'opening_exists, customer_not_found or location_not_found' })
  async correct(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createCustomerEntrySchema }) body: CreateCustomerEntryBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.customers.correct(business, body, write));
  }
}
