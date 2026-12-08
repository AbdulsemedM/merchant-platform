import { v7 as uuid } from 'uuid';
import { auditLog } from '../database/schema.js';
import type { Tx } from '../database/tenant-db.js';

export interface Actor {
  businessId: string;
  userId: string;
  deviceId: string | null;
}

/**
 * Records a write in the audit log. Call it with the same `tx` as the write,
 * so both commit or neither does (slice 1 spec §4.12).
 */
export async function audit(
  tx: Tx,
  actor: Actor,
  action: string,
  entity: string,
  entityId: string,
  before: unknown,
  after: unknown,
) {
  await tx.insert(auditLog).values({
    id: uuid(),
    businessId: actor.businessId,
    actorUserId: actor.userId,
    deviceId: actor.deviceId,
    action,
    entity,
    entityId,
    before: before ?? null,
    after: after ?? null,
  });
}
