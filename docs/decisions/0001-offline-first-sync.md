# ADR 0001 — Offline-first synchronization model

- **Status:** Accepted (v0.5, D-016; client engine D-028)
- **Date:** 2026-12-08

## Context

Target merchants (Merkato, mini-markets, Gebeya shops) cannot depend on reliable internet. Sales, payments and stock receiving must work without a connection, on several devices per branch, and must merge safely later. Retrofitting offline support onto an online-first data layer means rewriting that layer, so the model is fixed now.

## Decision

1. **Local DB is the UI's source of truth.** The Flutter app reads and writes SQLite (Drift). Screens never wait on the network.
2. **Client-generated IDs.** Every record gets a UUIDv7 on the device. The ID is also the idempotency key.
3. **Two kinds of data:**
   - **Commands (append-only):** sale, payment, purchase receipt, stock adjustment, stock count, expense/income, debt collection, transfer dispatch/receive. Written locally together with an **outbox** row in the same Drift transaction. Never edited after completion; mistakes are corrected with reversing commands.
   - **Master data (mutable):** products, units, prices, customers, suppliers, branches, memberships. Each row carries a `version`. An update sends the base version; the server rejects a stale version with a conflict the user resolves.
4. **Push.** The sync worker sends outbox commands in order. The server applies each command in one DB transaction (record + stock movements + ledger entries + audit + change-feed rows) and is idempotent: a command ID already applied returns the original result.
5. **Server-side rules on apply:**
   - Stock may go negative (D-021); negative balances are flagged, not rejected.
   - Multi-step workflows (transfers) are server state machines. An invalid transition (e.g. second receipt) is rejected; the device shows who already did it.
   - Permissions are re-checked against the actor at apply time. If the actor was deactivated or lost the permission while offline, the command is **quarantined** for owner review — neither silently applied nor dropped.
6. **Pull.** Every server write appends to a per-business change feed with a monotonic `server_seq`. Devices pull `since=<cursor>`, filtered to the branches and data the user may see, and upsert locally.
7. **Transaction numbers** are human-readable and collision-free offline: `<branch code>-<device code>-<per-device counter>`, e.g. `MK1-D03-000123`.
8. **Snapshots.** Command lines store the name, unit, conversion factor and price used, so later master-data edits never change history.
9. **Freshness.** Screens that show stock or balances show when data was last synced.
10. **Clocks.** Commands carry device time (`occurred_at`) and the server records receipt time (`received_at`). Reports use `occurred_at`; audit shows both.

## Implementation on synclane

The client side is built on [synclane](https://pub.dev/packages/synclane) 1.0 (`synclane`, `synclane_drift`, `synclane_dio`, `synclane_flutter`; `synclane_test` in tests), pinned to exact versions. We do not write our own outbox, retry or lease logic. Gaps found here are fixed upstream in synclane, not worked around in the app.

| Decision above | How it maps to synclane |
|---|---|
| Outbox in the same transaction (3) | `OperationQueue.enqueue` inside the same Drift transaction as the local write; `DriftSyncStorage` shares the app database. |
| Client IDs (2) | Records are created with their UUIDv7 as the entity ID, so the server keeps it and `applyAcknowledgement` never needs to re-key. |
| Idempotency (4) | `DioSyncTransport` sends the operation's key as `Idempotency-Key`. The server stores it per business and returns the original response for a repeat. |
| Master-data versions (3) | `SyncMutation.update(baseVersion: row.version)`. Queued edits move to the version each acknowledgement returns. |
| Ordering | Per-entity order, plus `references` (e.g. a sale references its customer) so a command waits for the create it depends on. |
| Pull (6) | One `PullEndpoint` per entity, e.g. `GET /sync/products/changes?cursor=`. All of them read the same per-business change feed filtered by entity type; the cursor is `server_seq`. |
| Freshness (9) | Last successful pull per entity, read from synclane's checkpoints. |

**Account = business.** `activeAccount` returns the selected business ID and operations are enqueued with `accountId: businessId`. A PIN quick-switch between staff on one device does not pause sync. Operations for a business that is not selected wait until it is selected again; the business switcher shows their pending count.

**Status codes the API uses for sync endpoints.** synclane treats `409` and `412` as conflicts and other `4xx` as rejections. A rejection also rejects every queued operation that references it. So:

- `412 Precondition Failed`: stale `baseVersion` on master data. This is the only conflict, resolved by the entity's `conflictResolver` (server wins for prices and units; manual for customer details).
- `422 Unprocessable Content`: a business-rule violation the device can't fix by retrying, such as an invalid transfer transition. Rare for commands.
- `409` is never sent, so the default `HttpResponseClassifier` is enough.
- **Quarantine is a success.** A command whose actor lost permission offline is stored and returns `202` with `status: "quarantined"`. Returning `4xx` would reject the customer payment queued after that sale, which loses real money records.

**Known gaps, to raise upstream if they hurt in the pilot:** one HTTP request per operation (no batch push), and one pull request per entity per sync run. Both are acceptable at pilot volumes (tens of sales per device per hour).

## Consequences

- Stock and balance screens on a device are eventually consistent; UX must make staleness visible.
- Every business operation must be expressible as an idempotent command — this shapes every slice's API.
- The server needs a sync module (push/pull endpoints, change feed, quarantine) before business slices can ship (slice 2).
- Local data on devices must be protected (device registration, revocation, wiping on sign-out).

## Alternatives considered

- **Online-first with request retry queue** — rejected: retries alone don't handle duplicates, conflicts, or reading data while offline.
- **CRDT / generic replication (e.g. PowerSync, ElectricSQL)** — not chosen for now: business rules (permissions, state machines, quarantine) still need custom server logic; can be revisited if the custom sync becomes costly.
