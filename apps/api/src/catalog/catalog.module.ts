import { Module } from '@nestjs/common';
import { BusinessAccessGuard } from '../business/business-access.js';
import { CatalogController } from './catalog.controller.js';
import { ListsService } from './lists.service.js';
import { PricesService } from './prices.service.js';
import { ProductsService } from './products.service.js';

/** Slice 3: products, units, prices, categories and price levels. */
@Module({
  controllers: [CatalogController],
  providers: [BusinessAccessGuard, ProductsService, PricesService, ListsService],
})
export class CatalogModule {}
