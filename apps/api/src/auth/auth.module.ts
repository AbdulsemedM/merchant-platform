import { Module } from '@nestjs/common';
import { AuthController, MeController } from './auth.controller.js';
import { AuthService } from './auth.service.js';
import { JwtAuth } from './jwt-auth.provider.js';
import { LogMailer, Mailer } from './mailer.js';
import { UsersService } from './users.service.js';

@Module({
  controllers: [AuthController, MeController],
  providers: [AuthService, UsersService, JwtAuth, { provide: Mailer, useClass: LogMailer }],
  exports: [Mailer],
})
export class AuthModule {}
