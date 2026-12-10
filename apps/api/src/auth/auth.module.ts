import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Env } from '../config/env.js';
import { AuthController, MeController } from './auth.controller.js';
import { AuthService } from './auth.service.js';
import { JwtAuth } from './jwt-auth.provider.js';
import { LogMailer, Mailer, SmtpMailer } from './mailer.js';
import { UsersService } from './users.service.js';

@Module({
  controllers: [AuthController, MeController],
  providers: [
    AuthService,
    UsersService,
    JwtAuth,
    {
      provide: Mailer,
      inject: [ConfigService],
      useFactory: (config: ConfigService<Env, true>): Mailer => {
        const host = config.get('SMTP_HOST', { infer: true });
        if (!host) {
          new Logger('Mailer').warn('SMTP_HOST is not set: sign-in codes go to this log');
          return new LogMailer();
        }
        const user = config.get('SMTP_USER', { infer: true })!;
        return new SmtpMailer({
          host,
          port: config.get('SMTP_PORT', { infer: true }),
          user,
          password: config.get('SMTP_PASSWORD', { infer: true })!,
          from: config.get('MAIL_FROM', { infer: true }) ?? `Vexon <${user}>`,
        });
      },
    },
  ],
  exports: [Mailer],
})
export class AuthModule {}
