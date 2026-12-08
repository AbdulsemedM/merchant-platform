# ADR 0001 — Offline-first synchronization model

- **Status:** Accepted (v0.5, D-016)
- **Date:** 2026-12-08

## Context

Target merchants (Merkato, mini-markets, Gebeya shops) cannot depend on reliable internet. Sales, payments and stock receiving must work without a connection, on several devices per branch, and must merge safely later. Retrofitting offline support onto an online-first data layer means rewriting that layer, so the model is fixed now.

## Decision

1. **Local DB is the UI's source of truth.** The Flutter app reads and writes SQLite (Drift). Screens never wait on the network.
2. **Client-generated IDs.** Every record gets a UUIDv7 on the device. The ID is also the idempotency key.
3. **Two kinds of data:**
   - **Commands (append-only):** sale, payment, purchase receipt, stock adjustment, stock count, expense/income, debt collection, transfer dispatch/receive. Written locally together with an **outbox** row in the same Drift transaction. Never edited after completion; mistakes are corrected with reversing commands.
   - **Master data (mutable):** products, units, prices, customers, suppliers, branches, memberships. Each row carries a `version`. An update sends the base version; the server rejects a stale version with a conflict the user resolves.
4. **Push.** The sync worker sends outbox commands in order, in batches. The server applies each command in one DB transaction (record + stock movements + ledger entries + audit + change-feed rows) and is idempotent: a command ID already applied returns the original result.
5. **Server-side rules on apply:**
   - Stock may go negative (D-021); negative balances are flagged, not rejected.
   - Multi-step workflows (transfers) are server state machines. An invalid transition (e.g. second receipt) is rejected; the device shows who already did it.
   - Permissions are re-checked against the actor at apply time. If the actor was deactivated or lost the permission while offline, the command is **quarantined** for owner review — neither silently applied nor dropped.
6. **Pull.** Every server write appends to a per-business change feed with a monotonic `server_seq`. Devices pull `since=<cursor>`, filtered to the branches and data the user may see, and upsert locally.
7. **Transaction numbers** are human-readable and collision-free offline: `<branch code>-<device code>-<per-device counter>`, e.g. `MK1-D03-000123`.
8. **Snapshots.** Command lines store the name, unit, conversion factor and price used, so later master-data edits never change history.
9. **Freshness.** Screens that show stock or balances show when data was last synced.
10. **Clocks.** Commands carry device time (`occurred_at`) and the server records receipt time (`received_at`). Reports use `occurred_at`; audit shows both.

## Consequences

- Stock and balance screens on a device are eventually consistent; UX must make staleness visible.
- Every business operation must be expressible as an idempotent command — this shapes every slice's API.
- The server needs a sync module (push/pull endpoints, change feed, quarantine) before business slices can ship (slice 2).
- Local data on devices must be protected (device registration, revocation, wiping on sign-out).

## Alternatives considered

- **Online-first with request retry queue** — rejected: retries alone don't handle duplicates, conflicts, or reading data while offline.
- **CRDT / generic replication (e.g. PowerSync, ElectricSQL)** — not chosen for now: business rules (permissions, state machines, quarantine) still need custom server logic; can be revisited if the custom sync becomes costly.
