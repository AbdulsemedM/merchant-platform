# ADR 0003 — NestJS modular monolith, Drizzle ORM, PostgreSQL RLS

- **Status:** Accepted (v0.5, D-014, D-025)
- **Date:** 2026-12-08

## Context

The backend must apply ledger-style commands atomically, enforce tenant isolation and branch permissions, and stay maintainable for a small team.

## Decision

- **NestJS (TypeScript) modular monolith.** One deployable; modules per domain area (auth, businesses, branches, permissions, catalog, inventory, sales, purchasing, customers, bookkeeping, reports, sync). Modules talk through services, not each other's tables.
- **Drizzle ORM** for schema, migrations and queries — SQL-level control for ledger and reporting queries, typed results, no hidden lazy loading.
- **Tenant isolation, two layers:**
  1. Application: every tenant table has `business_id`; guards resolve the caller's membership and branch permissions for every request.
  2. Database: PostgreSQL **row-level security** on tenant tables. Each request runs in a transaction that does `SET LOCAL app.business_id = '<id>'`; policies compare `business_id = current_setting('app.business_id')::uuid`. The app connects as a non-owner role so RLS cannot be bypassed.
- **Atomicity:** each command is applied in one DB transaction that writes the record, stock movements, stock balance projection, ledger entries, audit log and change-feed rows together.
- **Contract:** OpenAPI generated from NestJS (`@nestjs/swagger`) and committed to `packages/api-contract/`; the Dart client is generated from it.
- **Runtime:** Node 22 LTS, pnpm workspace, Docker image for deployment.

## Consequences

- Migrations must add RLS policies for every new tenant table (checklist item in every slice spec).
- Cross-business admin tooling must use a separate, audited role.
- Microservices can be split out later along module boundaries if needed.
