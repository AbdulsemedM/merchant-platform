# API (NestJS)

Modular monolith: Drizzle ORM on PostgreSQL, OpenAPI via `@nestjs/swagger`, health checks via `@nestjs/terminus`.

```sh
cp .env.example .env
docker compose -f ../../infra/docker-compose.yml up -d postgres
pnpm start:dev            # http://localhost:3000/health · /ready · /docs
pnpm test                 # unit
pnpm test:e2e             # needs Postgres
pnpm lint && pnpm typecheck
pnpm openapi              # regenerate packages/api-contract/openapi.json
```

| Endpoint | Purpose |
|---|---|
| `GET /health` | Liveness — no dependencies |
| `GET /ready` | Readiness — 503 when Postgres is unreachable |
| `GET /docs` | Swagger UI (`/docs-json` for the document) |

Rules for code in this app are in `AGENTS.md` and `docs/decisions/` at the repository root.
