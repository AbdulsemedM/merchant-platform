import { Body, Controller, Get, HttpCode, HttpStatus, Ip, Patch, Post } from '@nestjs/common';
import { CurrentUser, Public } from '@nestjs/authentication';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { AppError } from '../common/app-error.js';
import {
  errorBody,
  publicUser,
  type RefreshBody,
  refreshSchema,
  type StartBody,
  startResponse,
  startSchema,
  tokenPair,
  type UpdateMeBody,
  updateMeSchema,
  type VerifyBody,
  verifyResponse,
  verifySchema,
} from './auth.schemas.js';
import { AuthService } from './auth.service.js';
import { parseIdentifier } from './identifier.js';
import type { AuthUser } from './jwt-auth.provider.js';
import { UsersService } from './users.service.js';

@ApiTags('auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  /** Sends a 6-digit code to the account's email. The answer never says whether the account exists. */
  @Public()
  @Post('code/start')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiResponse({ status: 202, standardSchema: startResponse })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'invalid_identifier' })
  @ApiResponse({ status: 429, standardSchema: errorBody, description: 'too_many_requests, with Retry-After' })
  start(@Body({ schema: startSchema }) body: StartBody, @Ip() ip: string) {
    const identifier = parseIdentifier(body.identifier);
    if (!identifier) {
      throw new AppError(HttpStatus.BAD_REQUEST, 'invalid_identifier', 'Enter an email address or an Ethiopian mobile number.');
    }
    return this.auth.start(identifier, ip, body.language);
  }

  /** Checks the code, registers the device and signs in (creating the account on first sign-up). */
  @Public()
  @Post('code/verify')
  @HttpCode(HttpStatus.OK)
  @ApiResponse({ status: 200, standardSchema: verifyResponse })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'code_invalid (details.attemptsLeft) or code_expired' })
  verify(@Body({ schema: verifySchema }) body: VerifyBody) {
    return this.auth.verify(body.challengeId, body.code, body.device, body.language);
  }

  /** Rotates the refresh token. Reusing an old one signs every holder of that session out. */
  @Public()
  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  @ApiResponse({ status: 200, standardSchema: tokenPair })
  @ApiResponse({ status: 401, standardSchema: errorBody, description: 'invalid_refresh_token' })
  refresh(@Body({ schema: refreshSchema }) body: RefreshBody) {
    return this.auth.refresh(body.refreshToken);
  }

  /** Ends this device's session. */
  @ApiBearerAuth()
  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  async logout(@CurrentUser('id') userId: string, @Body({ schema: refreshSchema }) body: RefreshBody) {
    await this.auth.logout(userId, body.refreshToken);
  }
}

@ApiTags('me')
@ApiBearerAuth()
@Controller('me')
export class MeController {
  constructor(private readonly users: UsersService) {}

  @Get()
  @ApiResponse({ status: 200, standardSchema: publicUser })
  get(@CurrentUser() user: AuthUser) {
    return this.users.get(user.id);
  }

  @Patch()
  @ApiResponse({ status: 200, standardSchema: publicUser })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'invalid_phone' })
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'phone_taken' })
  update(@CurrentUser() user: AuthUser, @Body({ schema: updateMeSchema }) body: UpdateMeBody) {
    return this.users.update(user.id, body);
  }
}
