import { Body, Controller, Get, HttpCode, HttpStatus, Param, Patch, Post, Query, Res, UseGuards } from '@nestjs/common';
import { CurrentUser } from '@nestjs/authentication';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { z } from 'zod';
import { errorBody } from '../auth/auth.schemas.js';
import type { AuthUser } from '../auth/jwt-auth.provider.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness, RequirePermission } from './business-access.js';
import { SyncWrite } from '../sync/sync-write.decorator.js';
import { send, Write, type WriteRequest } from '../sync/write.js';
import {
  accessResponse,
  type AuditQuery,
  auditPageResponse,
  auditQuerySchema,
  businessResponse,
  type CreateBusinessBody,
  createBusinessSchema,
  type CreateLocationBody,
  createLocationSchema,
  deviceResponse,
  type InviteMemberBody,
  inviteMemberSchema,
  locationResponse,
  memberResponse,
  myBusinessesResponse,
  type UpdateBusinessBody,
  updateBusinessSchema,
  type UpdateLocationBody,
  updateLocationSchema,
  type UpdateMemberBody,
  updateMemberSchema,
} from './business.schemas.js';
import { BusinessesService } from './businesses.service.js';
import { DevicesService } from './devices.service.js';
import { LocationsService } from './locations.service.js';
import { MembersService } from './members.service.js';

const id = z.uuid();

/** 201 when created, 200 when the id already existed (a retried request). */
function createdOr200(res: Response, created: boolean) {
  res.status(created ? HttpStatus.CREATED : HttpStatus.OK);
}

@ApiTags('businesses')
@ApiBearerAuth()
@Controller()
export class MyBusinessesController {
  constructor(private readonly businesses: BusinessesService) {}

  @Post('businesses')
  @ApiResponse({ status: 201, standardSchema: businessResponse })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'phone_required' })
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'id_conflict' })
  async create(@CurrentUser() user: AuthUser, @Body({ schema: createBusinessSchema }) body: CreateBusinessBody, @Res({ passthrough: true }) res: Response) {
    const result = await this.businesses.create(user, body);
    createdOr200(res, result.created);
    return result.business;
  }

  /** The business switcher: active memberships and pending invitations. */
  @Get('me/businesses')
  @ApiResponse({ status: 200, standardSchema: myBusinessesResponse })
  mine(@CurrentUser() user: AuthUser) {
    return this.businesses.listMine(user);
  }

  @Post('invitations/:membershipId/accept')
  @HttpCode(HttpStatus.OK)
  @ApiResponse({ status: 200, standardSchema: z.object({ business: businessResponse, membershipId: z.uuid() }) })
  @ApiResponse({ status: 404, standardSchema: errorBody, description: 'invitation_not_found' })
  accept(@CurrentUser() user: AuthUser, @Param('membershipId', { schema: id }) membershipId: string) {
    return this.businesses.acceptInvitation(user, membershipId);
  }
}

@ApiTags('businesses')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed, device_revoked or permission_denied' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid')
export class BusinessController {
  constructor(
    private readonly businesses: BusinessesService,
    private readonly locations: LocationsService,
    private readonly members: MembersService,
    private readonly devices: DevicesService,
  ) {}

  /** The caller's roles and effective permissions here, and this device's code. */
  @Get('access')
  @ApiResponse({ status: 200, standardSchema: accessResponse })
  access(@CurrentBusiness() business: BusinessRequest) {
    return this.businesses.access(business);
  }

  /**
   * The business's details, on receipts too (slice 5 spec §3.4), and its settings: the app's lock
   * time (slice 1 spec §3.3), prices by location and tax (slice 3 spec §4.5, §4.11). Owners only.
   */
  @Patch()
  @RequirePermission('business.owner')
  @SyncWrite()
  @ApiResponse({ status: 200, standardSchema: businessResponse })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'invalid_phone' })
  @ApiResponse({ status: 412, standardSchema: errorBody, description: 'version_conflict (details.current holds the current state)' })
  async updateBusiness(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: updateBusinessSchema }) body: UpdateBusinessBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.businesses.update(business, body, write));
  }

  // ---- Locations ----

  @Get('locations')
  @ApiResponse({ status: 200, standardSchema: z.array(locationResponse) })
  listLocations(@CurrentBusiness() business: BusinessRequest) {
    return this.locations.list(business);
  }

  @Post('locations')
  @RequirePermission('locations.manage')
  @SyncWrite()
  @ApiResponse({ status: 201, standardSchema: locationResponse })
  @ApiResponse({ status: 200, standardSchema: locationResponse, description: 'The id already existed (a retry)' })
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'location_code_taken (details.suggestion) or id_conflict' })
  async createLocation(
    @CurrentBusiness() business: BusinessRequest,
    @Body({ schema: createLocationSchema }) body: CreateLocationBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.locations.create(business, body, write));
  }

  @Patch('locations/:locationId')
  @RequirePermission('locations.manage')
  @SyncWrite()
  @ApiResponse({ status: 200, standardSchema: locationResponse })
  @ApiResponse({ status: 412, standardSchema: errorBody, description: 'version_conflict (details.current holds the current state)' })
  @ApiResponse({ status: 422, standardSchema: errorBody, description: 'location_code_taken (details.suggestion)' })
  async updateLocation(
    @CurrentBusiness() business: BusinessRequest,
    @Param('locationId', { schema: id }) locationId: string,
    @Body({ schema: updateLocationSchema }) body: UpdateLocationBody,
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    return send(res, await this.locations.update(business, locationId, body, write));
  }

  // ---- Members ----

  @Get('members')
  @RequirePermission('employees.manage')
  @ApiResponse({ status: 200, standardSchema: z.array(memberResponse) })
  listMembers(@CurrentBusiness() business: BusinessRequest) {
    return this.members.list(business);
  }

  @Post('members')
  @RequirePermission('employees.manage')
  @ApiResponse({ status: 201, standardSchema: memberResponse })
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'member_exists' })
  async invite(
    @CurrentBusiness() business: BusinessRequest,
    @CurrentUser() user: AuthUser,
    @Body({ schema: inviteMemberSchema }) body: InviteMemberBody,
    @Res({ passthrough: true }) res: Response,
  ) {
    const result = await this.members.invite(business, user, body);
    createdOr200(res, result.created);
    return result.member;
  }

  @Patch('members/:memberId')
  @RequirePermission('employees.manage')
  @ApiResponse({ status: 200, standardSchema: memberResponse })
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'last_owner or not_accepted' })
  @ApiResponse({ status: 412, standardSchema: errorBody, description: 'version_conflict' })
  updateMember(
    @CurrentBusiness() business: BusinessRequest,
    @Param('memberId', { schema: id }) memberId: string,
    @Body({ schema: updateMemberSchema }) body: UpdateMemberBody,
  ) {
    return this.members.update(business, memberId, body);
  }

  // ---- Devices and audit ----

  @Get('devices')
  @RequirePermission('devices.manage')
  @ApiResponse({ status: 200, standardSchema: z.array(deviceResponse) })
  listDevices(@CurrentBusiness() business: BusinessRequest) {
    return this.devices.list(business);
  }

  @Post('devices/:deviceId/revoke')
  @RequirePermission('devices.manage')
  @HttpCode(HttpStatus.NO_CONTENT)
  async revokeDevice(@CurrentBusiness() business: BusinessRequest, @Param('deviceId', { schema: id }) deviceId: string) {
    await this.devices.revoke(business, deviceId);
  }

  @Get('audit')
  @RequirePermission('business.owner')
  @ApiResponse({ status: 200, standardSchema: auditPageResponse })
  auditLog(@CurrentBusiness() business: BusinessRequest, @Query({ schema: auditQuerySchema }) query: AuditQuery) {
    return this.devices.auditPage(business, query);
  }
}
