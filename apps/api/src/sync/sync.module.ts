import { Module } from '@nestjs/common';
import { BusinessAccessGuard } from '../business/business-access.js';
import { PullService } from './pull.service.js';
import { SyncController } from './sync.controller.js';

@Module({
  controllers: [SyncController],
  providers: [BusinessAccessGuard, PullService],
})
export class SyncModule {}
