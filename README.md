# Stock — Ethiopian Merchant Management Platform

Inventory, sales, purchasing and simple bookkeeping for Merkato wholesalers,
mini-markets and Gebeya shops. Amharic, Afaan Oromoo and English. Offline-first Android app.

## Layout

| Path | What |
|---|---|
| `docs/product-spec.md` | Product requirements — source of truth, with the decision register (§14) |
| `docs/decisions/` | Architecture decision records (ADRs) |
| `docs/slices/` | Per-slice feature specs, reviewed before implementation |
| `apps/mobile/` | Flutter app (Riverpod, Drift, go_router) |
| `apps/api/` | NestJS modular monolith (Drizzle, PostgreSQL) |
| `packages/api-contract/` | OpenAPI document generated from the API |
| `infra/` | docker-compose for local Postgres + API |

## Local development

Prerequisites: Flutter 3.35+, Node 22+, pnpm, Docker.

```sh
# Database + API
cp infra/.env.example infra/.env
docker compose -f infra/docker-compose.yml up -d postgres
pnpm install
pnpm --filter api start:dev        # http://localhost:3000/health, docs at /docs

# Mobile
cd apps/mobile
flutter pub get
flutter gen-l10n
flutter run
```

## Checks

```sh
pnpm --filter api lint && pnpm --filter api test
cd apps/mobile && flutter analyze && flutter test
```

## Working agreement

Work in small vertical slices (see roadmap in `docs/product-spec.md` §16). Each slice gets a
spec in `docs/slices/` — user flow, rules, data model, API, permissions, error states, acceptance
criteria — which is reviewed before code is written.
