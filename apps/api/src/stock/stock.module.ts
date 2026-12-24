import { Module } from '@nestjs/common';
import { BusinessAccessGuard } from '../business/business-access.js';
import { StockController } from './stock.controller.js';
import { StockService } from './stock.service.js';

/** Slice 4: the stock ledger, balances, counts. */
@Module({ controllers: [StockController], providers: [BusinessAccessGuard, StockService], exports: [StockService] })
export class StockModule {}
