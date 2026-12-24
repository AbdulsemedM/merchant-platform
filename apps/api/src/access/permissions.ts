/**
 * Permission catalogue and role templates (slice 1 spec §5, D-031).
 * Slice 1 enforces the identity/administration permissions; later slices
 * enforce the rest as they add those features.
 */
export const PERMISSIONS = [
  'sales.create',
  'sales.discount',
  'sales.return',
  'sales.credit',
  'prices.change',
  'products.manage',
  'costs.view',
  'customers.manage',
  'payments.customer_collect',
  'payments.supplier_pay',
  'expenses.record',
  'stock.view',
  'stock.receive',
  'stock.adjust',
  'stock.count',
  'transfers.approve',
  'reports.location',
  'reports.consolidated',
  'employees.manage',
  'locations.manage',
  'devices.manage',
  'data.export',
  'business.owner',
] as const;

export type Permission = (typeof PERMISSIONS)[number];

export const ROLES = ['owner', 'manager', 'cashier', 'storekeeper'] as const;
export type Role = (typeof ROLES)[number];

const MANAGER: readonly Permission[] = [
  'sales.create',
  'sales.discount',
  'sales.return',
  'sales.credit',
  'prices.change',
  'products.manage',
  'customers.manage',
  'payments.customer_collect',
  'payments.supplier_pay',
  'expenses.record',
  'stock.view',
  'stock.receive',
  'stock.adjust',
  'stock.count',
  'transfers.approve',
  'reports.location',
  'employees.manage',
];

export const ROLE_TEMPLATES: Readonly<Record<Role, ReadonlySet<Permission>>> = {
  owner: new Set(PERMISSIONS),
  manager: new Set(MANAGER),
  cashier: new Set<Permission>(['sales.create', 'payments.customer_collect', 'stock.view']),
  storekeeper: new Set<Permission>(['stock.view', 'stock.receive', 'stock.adjust', 'stock.count']),
};

/** Personal changes can't grant or remove ownership; that goes through owner management. */
export const OVERRIDABLE_PERMISSIONS: readonly Permission[] = PERMISSIONS.filter((p) => p !== 'business.owner');

export function isPermission(value: string): value is Permission {
  return (PERMISSIONS as readonly string[]).includes(value);
}

export interface MembershipAccess {
  status: 'invited' | 'active' | 'deactivated';
  /** Applies at every location. `owner` is always business-wide. */
  businessWideRole: Role | null;
  locations: readonly { locationId: string; role: Role }[];
  /** Personal changes; apply at every location the person is assigned to. */
  overrides: readonly { permission: string; granted: boolean }[];
}

/**
 * Permissions a member has at one location: the union of their role templates
 * there, plus personal grants, minus personal removals. An inactive member has none.
 */
export function permissionsAt(access: MembershipAccess, locationId: string): Set<Permission> {
  if (access.status !== 'active') return new Set();
  if (access.businessWideRole === 'owner') return new Set(PERMISSIONS);

  const roles: Role[] = [];
  if (access.businessWideRole) roles.push(access.businessWideRole);
  for (const a of access.locations) if (a.locationId === locationId) roles.push(a.role);
  if (roles.length === 0) return new Set();

  const result = new Set<Permission>();
  for (const role of roles) for (const p of ROLE_TEMPLATES[role]) result.add(p);
  for (const o of access.overrides) {
    if (!isPermission(o.permission) || o.permission === 'business.owner') continue;
    if (o.granted) result.add(o.permission);
    else result.delete(o.permission);
  }
  return result;
}

/**
 * Whether the member holds `permission` everywhere at once: through an owner
 * role, or a business-wide role (with personal changes). For changes that
 * apply at every location, such as business prices (slice 3 spec §5).
 */
export function canBusinessWide(access: MembershipAccess, permission: Permission): boolean {
  return access.businessWideRole !== null && permissionsAt(access, '').has(permission);
}

/** Whether the member holds `permission` at `locationId`, or at any of their locations when omitted. */
export function can(access: MembershipAccess, permission: Permission, locationId?: string): boolean {
  if (locationId) return permissionsAt(access, locationId).has(permission);
  // '' matches no location assignment, so it checks the business-wide role alone.
  const candidates = [...(access.businessWideRole ? [''] : []), ...access.locations.map((a) => a.locationId)];
  return candidates.some((id) => permissionsAt(access, id).has(permission));
}

/** Any of these, at any location, lets someone see customers, their numbers and what they owe (slice 6 spec §5). */
export const CUSTOMER_PERMISSIONS = ['sales.credit', 'payments.customer_collect', 'customers.manage'] as const satisfies readonly Permission[];

export const canSeeCustomers = (access: MembershipAccess) => CUSTOMER_PERMISSIONS.some((p) => can(access, p));
