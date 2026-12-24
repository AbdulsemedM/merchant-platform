import { z } from 'zod';

export const reviewSchema = z
  .strictObject({
    decision: z.enum(['accept', 'dismiss']),
    note: z.string().trim().min(1).max(500).nullable().optional(),
  })
  .refine((r) => r.decision === 'accept' || r.note, { path: ['note'], message: 'Say why it is dismissed.' });
export type ReviewBody = z.infer<typeof reviewSchema>;

export const quarantineResponse = z.object({
  /** Waiting for review, oldest first; at most 100. */
  commands: z.array(
    z.object({
      id: z.uuid(),
      /** `sales`, `sale-returns`, `stock-movements`, `stock-counts`, `customer-payments` or `customer-entries`. */
      entity: z.string(),
      entityId: z.uuid(),
      /** The command as the phone sent it. */
      body: z.record(z.string(), z.unknown()),
      /** `actor_deactivated`, `permission_denied`, `return_exceeds_sale` or `sale_quarantined`. */
      reason: z.string(),
      details: z.record(z.string(), z.unknown()).nullable(),
      actorUserId: z.uuid(),
      actorName: z.string().nullable(),
      /** The phone's number in this business: 2 is D02. */
      deviceCode: z.number().int().nullable(),
      occurredAt: z.iso.datetime().nullable(),
      receivedAt: z.iso.datetime(),
    }),
  ),
  /** Everything waiting, beyond the 100 too. */
  total: z.number().int(),
});

export const reviewResponse = z.object({
  id: z.uuid(),
  decision: z.enum(['accept', 'dismiss']),
  /** Returns held because of this sale that got the same decision (slice 5 spec §4.7). */
  alsoReviewed: z.array(z.uuid()),
});
