import { can, canBusinessWide, canSeeCustomers, type MembershipAccess, PERMISSIONS, permissionsAt, ROLE_TEMPLATES } from './permissions.js';

const member = (over: Partial<MembershipAccess>): MembershipAccess => ({
  status: 'active',
  businessWideRole: null,
  locations: [],
  overrides: [],
  ...over,
});

describe('permissions', () => {
  it('gives the owner every permission at any location', () => {
    expect(permissionsAt(member({ businessWideRole: 'owner' }), 'any').size).toBe(PERMISSIONS.length);
  });

  it('matches the spec table for templates', () => {
    expect(ROLE_TEMPLATES.cashier.has('sales.create')).toBe(true);
    expect(ROLE_TEMPLATES.cashier.has('sales.discount')).toBe(false);
    expect(ROLE_TEMPLATES.manager.has('costs.view')).toBe(false);
    expect(ROLE_TEMPLATES.manager.has('locations.manage')).toBe(false);
    expect(ROLE_TEMPLATES.storekeeper.has('sales.create')).toBe(false);
  });

  it('gives catalog management to owners and managers only (slice 3 §5)', () => {
    expect(ROLE_TEMPLATES.manager.has('products.manage')).toBe(true);
    expect(ROLE_TEMPLATES.storekeeper.has('products.manage')).toBe(false);
    expect(ROLE_TEMPLATES.cashier.has('products.manage')).toBe(false);
    const storekeeper = member({ locations: [{ locationId: 'A', role: 'storekeeper' }], overrides: [{ permission: 'products.manage', granted: true }] });
    expect(can(storekeeper, 'products.manage')).toBe(true);
  });

  it('gives credit and customer management to owners and managers, and shows customers to cashiers too (slice 6 §5)', () => {
    for (const p of ['sales.credit', 'customers.manage'] as const) {
      expect(ROLE_TEMPLATES.manager.has(p)).toBe(true);
      expect(ROLE_TEMPLATES.cashier.has(p) || ROLE_TEMPLATES.storekeeper.has(p)).toBe(false);
    }
    const at = (role: 'cashier' | 'storekeeper', overrides: MembershipAccess['overrides'] = []) => member({ locations: [{ locationId: 'A', role }], overrides });
    expect(canSeeCustomers(at('cashier'))).toBe(true);
    expect(canSeeCustomers(at('storekeeper'))).toBe(false);
    expect(canSeeCustomers(at('storekeeper', [{ permission: 'sales.credit', granted: true }]))).toBe(true);
    expect(canSeeCustomers(at('cashier', [{ permission: 'payments.customer_collect', granted: false }]))).toBe(false);
    expect(canSeeCustomers(member({ businessWideRole: 'owner', status: 'deactivated' }))).toBe(false);
  });

  it('holds a permission business-wide only through a business-wide role', () => {
    const shopManager = member({ locations: [{ locationId: 'A', role: 'manager' }] });
    expect(can(shopManager, 'prices.change', 'A')).toBe(true);
    expect(canBusinessWide(shopManager, 'prices.change')).toBe(false);
    expect(canBusinessWide(member({ businessWideRole: 'manager' }), 'prices.change')).toBe(true);
    expect(canBusinessWide(member({ businessWideRole: 'owner' }), 'prices.change')).toBe(true);
    expect(canBusinessWide(member({ businessWideRole: 'manager', overrides: [{ permission: 'prices.change', granted: false }] }), 'prices.change')).toBe(false);
    expect(canBusinessWide(member({ businessWideRole: 'owner', status: 'deactivated' }), 'prices.change')).toBe(false);
  });

  it('scopes location roles to their location', () => {
    const m = member({ locations: [{ locationId: 'A', role: 'cashier' }] });
    expect(can(m, 'sales.create', 'A')).toBe(true);
    expect(can(m, 'sales.create', 'B')).toBe(false);
  });

  it('unions roles held at the same location', () => {
    const m = member({
      locations: [
        { locationId: 'A', role: 'cashier' },
        { locationId: 'A', role: 'storekeeper' },
      ],
    });
    const at = permissionsAt(m, 'A');
    expect(at.has('sales.create') && at.has('stock.adjust')).toBe(true);
  });

  it('applies a business-wide role everywhere', () => {
    const m = member({ businessWideRole: 'manager' });
    expect(can(m, 'stock.adjust', 'X')).toBe(true);
    expect(can(m, 'employees.manage')).toBe(true);
  });

  it('adds and removes personal changes at every assigned location', () => {
    const m = member({
      locations: [
        { locationId: 'A', role: 'cashier' },
        { locationId: 'B', role: 'cashier' },
      ],
      overrides: [
        { permission: 'sales.discount', granted: true },
        { permission: 'payments.customer_collect', granted: false },
      ],
    });
    for (const loc of ['A', 'B']) {
      expect(can(m, 'sales.discount', loc)).toBe(true);
      expect(can(m, 'payments.customer_collect', loc)).toBe(false);
    }
    expect(can(m, 'sales.discount', 'C')).toBe(false);
  });

  it('ignores ownership and unknown permissions in personal changes', () => {
    const m = member({
      locations: [{ locationId: 'A', role: 'cashier' }],
      overrides: [
        { permission: 'business.owner', granted: true },
        { permission: 'no.such', granted: true },
      ],
    });
    expect(can(m, 'business.owner', 'A')).toBe(false);
    expect(permissionsAt(m, 'A').size).toBe(ROLE_TEMPLATES.cashier.size);
  });

  it('gives invited and deactivated members nothing', () => {
    for (const status of ['invited', 'deactivated'] as const) {
      expect(permissionsAt(member({ status, businessWideRole: 'owner' }), 'A').size).toBe(0);
    }
  });

  it('checks any location when none is given', () => {
    const m = member({
      businessWideRole: 'cashier',
      locations: [{ locationId: 'A', role: 'manager' }],
    });
    expect(can(m, 'employees.manage')).toBe(true);
    expect(can(m, 'locations.manage')).toBe(false);
  });
});
