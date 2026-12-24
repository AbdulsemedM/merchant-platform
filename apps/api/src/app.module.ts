import { Module, StandardSchemaValidationPipe } from '@nestjs/common';
import { APP_FILTER, APP_PIPE } from '@nestjs/core';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { AuthenticationModule } from '@nestjs/authentication';
import { AuthModule } from './auth/auth.module.js';
import { BusinessModule } from './business/business.module.js';
import { CatalogModule } from './catalog/catalog.module.js';
import { StockModule } from './stock/stock.module.js';
import { SalesModule } from './sales/sales.module.js';
import { CustomersModule } from './customers/customers.module.js';
import { QuarantineModule } from './quarantine/quarantine.module.js';
import { HttpErrorFilter } from './common/http-error.filter.js';
import { type Env, envSchema } from './config/env.js';
import { DatabaseModule } from './database/database.module.js';
import { HealthModule } from './health/health.module.js';
import { SyncModule } from './sync/sync.module.js';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true, validationSchema: envSchema }),
    // Global guard: every route needs a bearer token unless marked @Public().
    AuthenticationModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Env, true>) => ({
        accessToken: { key: config.get('JWT_SECRET', { infer: true }), ttl: '15m' },
        // Refresh tokens are our own, bound to registered devices (refresh_tokens table, ADR 0004).
        refreshToken: false,
      }),
    }),
    DatabaseModule,
    HealthModule,
    AuthModule,
    BusinessModule,
    SyncModule,
    CatalogModule,
    StockModule,
    SalesModule,
    CustomersModule,
    QuarantineModule,
  ],
  providers: [
    { provide: APP_PIPE, useClass: StandardSchemaValidationPipe },
    { provide: APP_FILTER, useClass: HttpErrorFilter },
  ],
})
export class AppModule {}
