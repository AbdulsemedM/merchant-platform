import { Body, Controller, Get, HttpCode, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { errorBody } from '../auth/auth.schemas.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness, RequirePermission } from '../business/business-access.js';
import { quarantineResponse, type ReviewBody, reviewResponse, reviewSchema } from './quarantine.schemas.js';
import { QuarantineService } from './quarantine.service.js';

/** What was held back for the owner (slice 5 spec §3.6, §4.7). Online only. */
@ApiTags('quarantine')
@ApiBearerAuth()
@ApiResponse({ status: 403, standardSchema: errorBody, description: 'access_removed, device_revoked or permission_denied' })
@ApiResponse({ status: 404, standardSchema: errorBody, description: 'business_not_found' })
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid/quarantine')
export class QuarantineController {
  constructor(private readonly quarantine: QuarantineService) {}

  /** What waits for review, oldest first. */
  @Get()
  @RequirePermission('business.owner')
  @ApiResponse({ status: 200, standardSchema: quarantineResponse })
  list(@CurrentBusiness() business: BusinessRequest) {
    return this.quarantine.list(business);
  }

  /**
   * Accept records the command with its original person, phone and time;
   * dismiss, with a note, changes nothing else. Returns held because of a
   * sale are reviewed with it.
   */
  @Post(':id/review')
  @HttpCode(200)
  @RequirePermission('business.owner')
  @ApiResponse({ status: 200, standardSchema: reviewResponse })
  @ApiResponse({ status: 404, standardSchema: errorBody, description: 'quarantined_command_not_found' })
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'opening_exists: the product got opening stock meanwhile' })
  @ApiResponse({
    status: 422,
    standardSchema: errorBody,
    description:
      'already_reviewed; command_invalid or command_unknown: it can only be dismissed; or what the command’s own endpoint refuses, such as sale_not_found for a return whose sale is not recorded',
  })
  review(
    @CurrentBusiness() business: BusinessRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body({ schema: reviewSchema }) body: ReviewBody,
  ) {
    return this.quarantine.review(business, id, body);
  }
}
