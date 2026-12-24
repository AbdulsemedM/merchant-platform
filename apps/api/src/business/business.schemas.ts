import { z } from 'zod';
import { OVERRIDABLE_PERMISSIONS, PERMISSIONS, ROLES } from '../access/permissions.js';

const name = z.string().trim().min(1).max(120);
const optionalText = (max: number) => z.string().trim().min(1).max(max).optional();
export const role = z.enum(ROLES);
export const nonOwnerRole = z.enum(['manager', 'cashier', 'storekeeper']);
export const locationKind = z.enum(['shop', 'warehouse']);
export const locationCode = z
  .string()
  .trim()
  .transform((s) => s.toUpperCase())
  .pipe(z.string().regex(/^[A-Z0-9]{2,4}$/, '2–4 letters or digits'));

// ---- Businesses -----------------------------------------------------------

export const createBusinessSchema = z.strictObject({
  /** Generated on the device (UUIDv7). Repeating a create with the same id returns the business. */
  id: z.uuid(),
  name,
  /** Defaults to the owner's phone. */
  phone: z.string().trim().max(20).optional(),
  type: z.enum(['wholesale', 'mini_market', 'shop', 'other']).optional(),
  city: optionalText(80),
  address: optionalText(200),
  tin: optionalText(20),
  firstLocation: z.strictObject({
    id: z.uuid(),
    name: name.default('Main shop'),
    kind: locationKind.default('shop'),
    /** Suggested from the name when omitted. */
    code: locationCode.optional(),
  }),
});
export type CreateBusinessBody = z.infer<typeof createBusinessSchema>;

/** A business's sales tax: its name on receipts, its rate in basis points (15% = 1500), and whether prices include it. */
export const businessTax = z.strictObject({
  name: z.string().trim().min(1).max(20),
  rateBp: z.number().int().min(0).max(10_000),
  included: z.boolean(),
});

export const businessResponse = z.object({
  id: z.uuid(),
  name: z.string(),
  type: z.string().nullable(),
  phone: z.string(),
  city: z.string().nullable(),
  address: z.string().nullable(),
  tin: z.string().nullable(),
  lockAfterMinutes: z.number().int().describe('The app locks after this many minutes without a touch'),
  pricesPerLocation: z.boolean().describe('Locations may have their own prices (slice 3 spec §4.5)'),
  tax: businessTax.nullable().describe('The sales tax, if the business has one (slice 3 spec §4.11)'),
  version: z.number().int(),
});

/** Lock time choices: 1 to 60 minutes (slice 1 spec §3.3). */
export const lockAfterMinutes = z.number().int().min(1).max(60);

export const updateBusinessSchema = z.strictObject({
  name: name.optional(),
  /** Can be changed, not removed (D-030). */
  phone: z.string().trim().max(20).optional(),
  /** These three are on receipts when set (slice 5 spec §3.4); `null` removes one. */
  city: optionalText(80).nullable(),
  address: optionalText(200).nullable(),
  tin: optionalText(20).nullable(),
  lockAfterMinutes: lockAfterMinutes.optional(),
  pricesPerLocation: z.boolean().optional(),
  /** `null` turns the tax off. */
  tax: businessTax.nullable().optional(),
  /** When given, the update is refused with 412 if the business changed since. */
  version: z.number().int().positive().optional(),
});
export type UpdateBusinessBody = z.infer<typeof updateBusinessSchema>;

export const myBusinessesResponse = z.object({
  businesses: z.array(z.object({ business: businessResponse, membershipId: z.uuid(), role: role.nullable() })),
  invitations: z.array(
    z.object({ membershipId: z.uuid(), businessId: z.uuid(), businessName: z.string(), invitedName: z.string().nullable() }),
  ),
});

// ---- Locations ------------------------------------------------------------

export const locationResponse = z.object({
  id: z.uuid(),
  kind: locationKind,
  name: z.string(),
  code: z.string(),
  canSell: z.boolean(),
  active: z.boolean(),
  version: z.number().int(),
});

export const createLocationSchema = z.strictObject({
  id: z.uuid(),
  kind: locationKind,
  name,
  code: locationCode.optional(),
  /** Defaults to on for shops, off for warehouses (D-029). */
  canSell: z.boolean().optional(),
});
export type CreateLocationBody = z.infer<typeof createLocationSchema>;

export const updateLocationSchema = z.strictObject({
  name: name.optional(),
  code: locationCode.optional(),
  canSell: z.boolean().optional(),
  active: z.boolean().optional(),
  /** When given, the update is refused with 412 if the location changed since. */
  version: z.number().int().positive().optional(),
});
export type UpdateLocationBody = z.infer<typeof updateLocationSchema>;

// ---- Access ---------------------------------------------------------------

export const accessResponse = z.object({
  membershipId: z.uuid(),
  businessWideRole: role.nullable(),
  locations: z.array(z.object({ locationId: z.uuid(), role })),
  overrides: z.array(z.object({ permission: z.string(), granted: z.boolean() })),
  /** Effective permissions per location the member can work at. */
  permissionsByLocation: z.record(z.string(), z.array(z.enum(PERMISSIONS))),
  deviceCode: z.string().describe('This device in transaction numbers, e.g. D03'),
  lastNumber: z.number().int().describe('The highest counter this device has used in a sale or return number here; 0 for none'),
  lockAfterMinutes: z.number().int().describe("The business's lock time, cached by the app"),
});

// ---- Members --------------------------------------------------------------

const assignments = z.array(z.strictObject({ locationId: z.uuid(), role: nonOwnerRole })).max(200);
const overrides = z
  .array(z.strictObject({ permission: z.enum(OVERRIDABLE_PERMISSIONS as [string, ...string[]]), granted: z.boolean() }))
  .max(OVERRIDABLE_PERMISSIONS.length);

export const inviteMemberSchema = z
  .strictObject({
    id: z.uuid(),
    email: z.email().transform((e) => e.trim().toLowerCase()),
    name: name,
    businessWideRole: role.optional(),
    locations: assignments.default([]),
    overrides: overrides.default([]),
  })
  .refine((b) => b.businessWideRole || b.locations.length > 0, {
    message: 'Give the person a business-wide role or at least one location.',
  });
export type InviteMemberBody = z.infer<typeof inviteMemberSchema>;

export const updateMemberSchema = z.strictObject({
  name: name.optional(),
  /** `null` removes the business-wide role. */
  businessWideRole: role.nullable().optional(),
  /** Replaces all location assignments. */
  locations: assignments.optional(),
  /** Replaces all personal changes. */
  overrides: overrides.optional(),
  status: z.enum(['active', 'deactivated']).optional(),
  version: z.number().int().positive().optional(),
});
export type UpdateMemberBody = z.infer<typeof updateMemberSchema>;

export const memberResponse = z.object({
  id: z.uuid(),
  userId: z.uuid().nullable(),
  email: z.string(),
  name: z.string().nullable(),
  status: z.enum(['invited', 'active', 'deactivated']),
  businessWideRole: role.nullable(),
  locations: z.array(z.object({ locationId: z.uuid(), role })),
  overrides: z.array(z.object({ permission: z.string(), granted: z.boolean() })),
  version: z.number().int(),
});

// ---- Devices and audit ----------------------------------------------------

export const deviceResponse = z.object({
  deviceId: z.uuid(),
  code: z.string(),
  model: z.string().nullable(),
  lastSeenAt: z.iso.datetime(),
  revokedAt: z.iso.datetime().nullable(),
  users: z.array(z.object({ userId: z.uuid(), name: z.string().nullable() })),
});

export const auditQuerySchema = z.object({
  /** Cursor: the last `id` of the previous page. */
  before: z.uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(50),
  entity: z.string().max(40).optional(),
});
export type AuditQuery = z.infer<typeof auditQuerySchema>;

export const auditPageResponse = z.object({
  items: z.array(
    z.object({
      id: z.uuid(),
      actorUserId: z.uuid(),
      deviceId: z.uuid().nullable(),
      action: z.string(),
      entity: z.string(),
      entityId: z.uuid(),
      before: z.unknown(),
      after: z.unknown(),
      occurredAt: z.iso.datetime(),
    }),
  ),
  nextBefore: z.uuid().nullable(),
});
