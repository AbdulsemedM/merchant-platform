import { Module } from '@nestjs/common';
import { BusinessAccessGuard } from '../business/business-access.js';
import { SalesController } from './sales.controller.js';
import { SalesService } from './sales.service.js';

/** Slice 5: sales, returns and their payments. */
@Module({ controllers: [SalesController], providers: [BusinessAccessGuard, SalesService], exports: [SalesService] })
export class SalesModule {}
