import { Module } from '@nestjs/common';
import { BusinessAccessGuard } from '../business/business-access.js';
import { CustomersController } from './customers.controller.js';
import { CustomersService } from './customers.service.js';

/** Slice 6: customers, what they owe, and money received from them. */
@Module({ controllers: [CustomersController], providers: [BusinessAccessGuard, CustomersService], exports: [CustomersService] })
export class CustomersModule {}
