import { HttpStatus, Injectable } from '@nestjs/common';
import { and, asc, desc, eq, inArray, isNull, lt } from 'drizzle-orm';
import { AppError } from '../common/app-error.js';
import { auditLog, businessDevices, devices, memberships, refreshTokens } from '../database/schema.js';
import { TenantDb } from '../database/tenant-db.js';
import { audit } from './audit.js';
import type { BusinessRequest } from './business-access.js';
import type { AuditQuery } from './business.schemas.js';
import { formatDeviceCode } from './location-code.js';

@Injectable()
export class DevicesService {
  constructor(private readonly db: TenantDb) {}

  /** Devices used in this business, with the members who signed in on each. */
  list(business: BusinessRequest) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const rows = await tx
        .select({ bd: businessDevices, device: devices })
        .from(businessDevices)
        .innerJoin(devices, eq(devices.id, businessDevices.deviceId))
        .where(eq(businessDevices.businessId, businessId))
        .orderBy(asc(businessDevices.code));
      const deviceIds = rows.map((r) => r.device.id);
      const usedBy = deviceIds.length
        ? await tx
            .selectDistinct({ deviceId: refreshTokens.deviceId, userId: memberships.userId, name: memberships.invitedName })
            .from(refreshTokens)
            .innerJoin(memberships, and(eq(memberships.userId, refreshTokens.userId), eq(memberships.businessId, businessId)))
            .where(inArray(refreshTokens.deviceId, deviceIds))
        : [];
      return rows.map(({ bd, device }) => ({
        deviceId: device.id,
        code: formatDeviceCode(bd.code),
        model: device.model,
        lastSeenAt: device.lastSeenAt.toISOString(),
        revokedAt: bd.revokedAt?.toISOString() ?? null,
        users: usedBy.filter((u) => u.deviceId === device.id).map((u) => ({ userId: u.userId!, name: u.name })),
      }));
    });
  }

  /**
   * Removes a device from this business (slice 1 spec §4.10). From then on
   * every request from it for this business is refused with `device_revoked`,
   * which tells the app to wipe the business's local data.
   */
  async revoke(business: BusinessRequest, deviceId: string) {
    const { businessId } = business.ctx;
    await this.db.inBusiness(business.ctx, async (tx) => {
      const where = and(eq(businessDevices.businessId, businessId), eq(businessDevices.deviceId, deviceId));
      const [before] = await tx.select().from(businessDevices).where(where).for('update');
      if (!before) throw new AppError(HttpStatus.NOT_FOUND, 'device_not_found', 'Device not found.');
      if (before.revokedAt) return;
      const [after] = await tx
        .update(businessDevices)
        .set({ revokedAt: new Date(), revokedBy: business.ctx.userId })
        .where(and(where, isNull(businessDevices.revokedAt)))
        .returning();
      await audit(tx, business.actor, 'device.revoke', 'device', deviceId, before, after);
    });
  }

  /** The audit log, newest first, paged by id (UUIDv7 ids sort by time). */
  auditPage(business: BusinessRequest, query: AuditQuery) {
    const { businessId } = business.ctx;
    return this.db.inBusiness(business.ctx, async (tx) => {
      const rows = await tx
        .select()
        .from(auditLog)
        .where(
          and(
            eq(auditLog.businessId, businessId),
            query.before ? lt(auditLog.id, query.before) : undefined,
            query.entity ? eq(auditLog.entity, query.entity) : undefined,
          ),
        )
        .orderBy(desc(auditLog.id))
        .limit(query.limit + 1);
      const items = rows.slice(0, query.limit).map((r) => ({
        id: r.id,
        actorUserId: r.actorUserId,
        deviceId: r.deviceId,
        action: r.action,
        entity: r.entity,
        entityId: r.entityId,
        before: r.before,
        after: r.after,
        occurredAt: r.occurredAt.toISOString(),
      }));
      return { items, nextBefore: rows.length > query.limit ? items[items.length - 1].id : null };
    });
  }
}
