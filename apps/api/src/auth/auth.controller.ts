import { Body, Controller, Get, HttpCode, HttpStatus, Ip, Patch, Post, Put } from '@nestjs/common';
import { CurrentUser, Public } from '@nestjs/authentication';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { AppError } from '../common/app-error.js';
import {
  errorBody,
  type PasswordSignInBody,
  passwordSignInSchema,
  publicUser,
  type RefreshBody,
  refreshSchema,
  type SetPasswordBody,
  setPasswordSchema,
  signInResponse,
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

  /** Signs in with an email or phone and a password (slice 1b §3.1). No email is sent. */
  @Public()
  @Post('password/sign-in')
  @HttpCode(HttpStatus.OK)
  @ApiResponse({ status: 200, standardSchema: signInResponse })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'invalid_identifier' })
  @ApiResponse({
    status: 401,
    standardSchema: errorBody,
    description: 'invalid_credentials: unknown account, no password yet, or wrong password',
  })
  @ApiResponse({ status: 429, standardSchema: errorBody, description: 'too_many_requests (too many wrong passwords), with Retry-After' })
  signIn(@Body({ schema: passwordSignInSchema }) body: PasswordSignInBody, @Ip() ip: string) {
    const identifier = parseIdentifier(body.identifier);
    if (!identifier) {
      throw new AppError(HttpStatus.BAD_REQUEST, 'invalid_identifier', 'Enter an email address or an Ethiopian mobile number.');
    }
    return this.auth.signInWithPassword(identifier, body.password, body.device, ip);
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
  constructor(
    private readonly users: UsersService,
    private readonly auth: AuthService,
  ) {}

  @Get()
  @ApiResponse({ status: 200, standardSchema: publicUser })
  get(@CurrentUser() user: AuthUser) {
    return this.users.get(user.id);
  }

  @Patch()
  @ApiResponse({ status: 200, standardSchema: publicUser })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'invalid_phone' })
  @ApiResponse({ status: 409, standardSchema: errorBody, description: 'phone_taken' })
  @ApiResponse({ status: 400, standardSchema: errorBody, description: 'phone_required: the phone can be changed, not removed' })
  update(@CurrentUser() user: AuthUser, @Body({ schema: updateMeSchema }) body: UpdateMeBody) {
    return this.users.update(user.id, body);
  }

  /** Sets the password, proven by the current one or by the token a correct code gave (slice 1b §4.6). */
  @Put('password')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiResponse({ status: 204 })
  @ApiResponse({
    status: 400,
    standardSchema: errorBody,
    description: 'password_too_short, password_too_long, password_too_common, password_token_invalid',
  })
  @ApiResponse({ status: 401, standardSchema: errorBody, description: 'invalid_credentials: wrong current password' })
  @ApiResponse({ status: 429, standardSchema: errorBody, description: 'too_many_requests, with Retry-After' })
  async setPassword(@CurrentUser('id') userId: string, @Body({ schema: setPasswordSchema }) body: SetPasswordBody) {
    await this.auth.setPassword(userId, body);
  }
}
