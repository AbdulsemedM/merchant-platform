import { defineRelations } from 'drizzle-orm';
import * as schema from './schema.js';

/** Relations for `db.query…`. Foreign keys themselves come from `references()` in the schema. */
export const relations = defineRelations(schema, (r) => ({
  memberships: {
    business: r.one.businesses({ from: r.memberships.businessId, to: r.businesses.id }),
    locations: r.many.membershipLocations({ from: r.memberships.id, to: r.membershipLocations.membershipId }),
    overrides: r.many.permissionOverrides({ from: r.memberships.id, to: r.permissionOverrides.membershipId }),
  },
}));
