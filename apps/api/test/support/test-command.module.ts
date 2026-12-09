import { Body, Controller, Module, Post, Res, UseGuards } from '@nestjs/common';
import type { Response } from 'express';
import { audit } from '../../src/business/audit.js';
import { BusinessAccessGuard, type BusinessRequest, CurrentBusiness } from '../../src/business/business-access.js';
import { TenantDb } from '../../src/database/tenant-db.js';
import { SyncWrite } from '../../src/sync/sync-write.decorator.js';
import { command, idempotent, send, Write, type WriteRequest } from '../../src/sync/write.js';

/**
 * A command entity that exists only in e2e tests, so the command path
 * (quarantine included) is tested before slice 4 adds the first real one.
 * Needs `sales.create` at the given location.
 */
@UseGuards(BusinessAccessGuard)
@Controller('businesses/:bid/test-commands')
class TestCommandController {
  constructor(private readonly db: TenantDb) {}

  @Post()
  @SyncWrite()
  async create(
    @CurrentBusiness() business: BusinessRequest,
    @Body() body: { id: string; locationId: string; occurredAt?: string },
    @Write() write: WriteRequest,
    @Res({ passthrough: true }) res: Response,
  ) {
    const result = await this.db.inBusiness(business.ctx, (tx) =>
      idempotent(tx, business.actor, write, () =>
        command(
          tx,
          business,
          {
            entity: 'test_commands',
            entityId: body.id,
            permission: 'sales.create',
            locationId: body.locationId,
            body,
            occurredAt: body.occurredAt ? new Date(body.occurredAt) : undefined,
          },
          async () => {
            await audit(tx, business.actor, 'test.command', 'test_command', body.id, null, body);
            return { status: 201, body: { id: body.id, status: 'applied' } };
          },
        ),
      ),
    );
    return send(res, result);
  }
}

@Module({ controllers: [TestCommandController], providers: [BusinessAccessGuard] })
export class TestCommandModule {}
