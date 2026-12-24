import { Module } from '@nestjs/common';
import { BusinessAccessGuard } from '../business/business-access.js';
import { CustomersModule } from '../customers/customers.module.js';
import { SalesModule } from '../sales/sales.module.js';
import { StockModule } from '../stock/stock.module.js';
import { QuarantineController } from './quarantine.controller.js';
import { QuarantineService } from './quarantine.service.js';

/** Slice 5: the owner's review of held-back commands. */
@Module({ imports: [SalesModule, StockModule, CustomersModule], controllers: [QuarantineController], providers: [BusinessAccessGuard, QuarantineService] })
export class QuarantineModule {}
