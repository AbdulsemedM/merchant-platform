import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { BusinessAccessGuard } from './business-access.js';
import { BusinessController, MyBusinessesController } from './business.controller.js';
import { BusinessesService } from './businesses.service.js';
import { DevicesService } from './devices.service.js';
import { LocationsService } from './locations.service.js';
import { MembersService } from './members.service.js';

@Module({
  imports: [AuthModule],
  controllers: [MyBusinessesController, BusinessController],
  providers: [BusinessAccessGuard, BusinessesService, LocationsService, MembersService, DevicesService],
})
export class BusinessModule {}
