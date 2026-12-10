# Slice 2 — Sync engine

- **Status:** Draft for review
- **Date:** 2026-12-09
- **Decisions used:** D-016, D-021, D-028 (ADR 0001), ADR 0003, ADR 0004
- **Depends on:** slice 1 (identity & tenancy). **Followed by:** slice 3 (catalog), the first slice whose data is written offline every day.

## 1. Goal

A change made on a phone with no connection is saved at once, sent when the phone is back online, applied exactly once, and named after the person who made it, even when several people share the phone. Changes made elsewhere reach every phone that may see them. People can always see whether their work has been sent.

Slice 2 builds the machinery that every later slice uses: the outbox on the phone, idempotent writes and quarantine on the server, the change feed, and the sync status screens. It is proven on one real entity, **locations**, before products and sales depend on it.

## 2. Scope

**In:**
- synclane wired into the app: storage in the app's Drift database, the Dio transport, triggers and status (ADR 0001)
- who sends a request versus who made the change (§4.1), which closes slice 1 open item 3
- idempotent writes: the same `Idempotency-Key` is applied once and answers the same way every time
- the per-business change feed and pull endpoints, filtered to what the phone may see
- quarantine of commands whose author lost permission while offline: stored, not applied, counted
- master-data versions: a stale edit gets `412`, and the phone resolves it
- **locations** as the first synced entity: created and edited offline by an owner, pulled by every phone in the business
- the business settings (name, lock time) pulled through the feed
- sync status: a sync indicator on Home, a sync screen with what is waiting and what failed, and pending counts in the business switcher
- warnings before an action that would lose unsent work (signing out, forgot PIN, a phone being removed)
- wiping a removed phone's unsent work, which needs one new synclane call (§11, item 2)

**Out (later slices):**
- products, stock, sales and every other business entity (slices 3–8); each adds its own entity on this machinery
- syncing members and permissions: administration stays online with the read-only cache from slice 1 (§11, item 1)
- reviewing quarantined commands (slice 10, pilot hardening). This slice stores them and shows the owner how many there are.
- background sync while the app is closed. Sync runs while the app is open (§4.10).
- batch push and a combined pull (ADR 0001, known gaps)

## 3. User flows

### 3.1 Working offline
1. Almaz renames the Merkato shop with no connection. The new name shows at once, everywhere in the app.
2. Home shows a small "1 change waiting to be sent" indicator.
3. When the phone is back online, or the app comes back to the foreground, it syncs on its own. The indicator clears, and "Last synced 10:42" shows on the sync screen.
4. Other phones in the business show the new name after their next sync.

### 3.2 Shared phone, offline
1. Almaz (owner) and Abebe (co-owner) share the shop phone. Both make changes offline, switching with their PINs.
2. When the phone reconnects, each change is sent under Almaz's or Abebe's name. The audit log shows the right person for each, and the same phone (slice 1 criterion 5).

### 3.3 Sync screen
Settings → Sync shows:
- the state: synced, syncing, offline, or "sign in again to send" (§4.1)
- when the business last synced
- what is waiting, in plain words ("Rename location Merkato shop"), with who made it and when
- what failed, with the reason in the person's language, and **Try again** or **Discard** (discarding asks first)
- **Sync now**

### 3.4 Edit conflict
1. Almaz renames a shop offline; meanwhile a co-owner renames it online.
2. When Almaz's phone syncs, the server refuses the stale edit (`412`).
3. For locations the server's version wins. The phone takes it and tells Almaz: "Merkato shop was changed on another phone. Your change was not saved." Each later entity chooses its own rule (ADR 0001).

### 3.5 Unsent work at risk
Before signing out, after "forgot PIN", and when the owner removes a phone (slice 1 already warns there), the app says how many changes on this phone haven't been sent and asks first. Changes from one person stay queued when another person signs out: the queue belongs to the business on this phone, not to one person.

## 4. Business rules

1. **Who sends, who made it.** The queue belongs to the business on this phone (ADR 0001: account = business). A request is sent with the access token of anyone signed in on the phone who is an active member of that business: the **carrier**. The person who made the change, the **actor**, is named in the request (`X-Actor-Id`). The carrier can differ from the actor: Abebe's queued edit is still sent after Abebe signs out, as long as someone in the business is signed in on the phone.
   - Why not each actor's own token: synclane picks a token per account, and a failed refresh pauses the whole account. One person's ended session would then stop everyone's work on that phone. Every signed-in person's tokens are already on the shared phone, so requiring the actor's own token wouldn't stop someone who controls the phone anyway.
   - If nobody in the business is signed in on the phone, its changes wait, and the sync screen says "Sign in to send".
2. **Checking the actor.** The server accepts `X-Actor-Id` only if that person has a membership in the business (any status) and has signed in on this phone at least once (a refresh token for that person and phone, revoked or not). Otherwise the request is refused with `403 actor_not_on_device`. With no header, the actor is the carrier.
3. **Permissions are checked against the actor, when the change arrives** (ADR 0001):
   - **Commands** (append-only, slices 4 onward): if the actor is deactivated, or no longer holds the permission at that location, the command is **quarantined**. It is stored, not applied, and the answer is `202` with `status: "quarantined"`. It is never rejected, because a rejection would also reject everything queued after it that refers to it, such as the payment after a sale.
   - **Master data** (locations now; products and customers later): a change without permission is refused with `403 permission_denied`. The phone shows it as failed, and the owner can redo it.
4. **Exactly once.** Every write that comes through sync carries an `Idempotency-Key` (the operation's key from synclane). The server stores, per business, the key, a hash of the request and the answer. A repeat with the same request gets the stored answer and changes nothing. A repeat with a different request gets `422 idempotency_key_reused`. Keys are kept as long as the business exists in the pilot: a phone can be offline for weeks.
5. **One transaction per change.** The record, its audit row, its change-feed row and its idempotency row commit together or not at all (extends slice 1 §4.12).
6. **Change feed.** Every server write to a synced entity appends a feed row: entity, ID, `upsert` or `delete`, the full new state, the version, and the location it belongs to (none for business-wide data). Feed numbers (`seq`) are per business and come from a counter on the business row, taken in the write's own transaction. A transaction that commits later can never get a smaller number, so a phone that pulled up to 120 never misses a 119 that committed afterwards.
7. **What a phone pulls.** A phone pulls what the people signed in on it may see, together: business-wide rows, plus rows for every location where at least one of them holds any permission. Each screen then shows only what the person using the app may see, from the slice 1 access cache. A cashier's phone shared with the owner therefore holds the owner's data, which is already on that phone for the owner.
8. **When what a phone may see changes.** The cursor includes a fingerprint of the locations the phone may see. If the fingerprint has changed (someone gained or lost a location, someone signed in or out), the server answers `410`. synclane then resyncs that entity from scratch, which adds what is newly visible and removes what isn't.
9. **Versions.** Master data carries an integer `version` (slice 1 already has it on locations). An edit sends its base version. A stale one gets `412 version_conflict` with the current state. The answer to a successful write sends the new version in `ETag`. Edits made one after another offline don't conflict with each other (synclane moves them to the version each acknowledgement returns).
10. **When sync runs.** When the app starts, when it returns to the foreground, when the connection comes back, when a retry is due, every 5 minutes while open, and on **Sync now**. Nothing runs while the app is closed in this slice, so a phone left closed sends its work the next time someone opens it. The sync screen and the switcher make that visible.
11. **Order.** Changes to one record are sent in order. A change that refers to another record waits for that record's creation; if the creation is rejected, so is the change that depends on it (synclane `references`).
12. **Other businesses' work.** Only the selected business syncs. Work queued for another business waits until it is selected again; the business switcher shows how many changes each business has waiting.
13. **Clocks.** Commands carry the phone's time (`occurredAt`). The server records when it received them (`receivedAt`). Reports use `occurredAt`; the audit log shows both. A phone clock more than a day off from the server's is logged, not refused.
14. **Removing a phone wipes its unsent work** for that business (slice 1 §4.10). This needs synclane to delete one account's queued operations (§11, item 2). Until that exists, slice 2 can't be finished.

## 5. Status codes for sync

| Code | Meaning | What the phone does |
|---|---|---|
| `200` / `201` | Applied, or a repeat of an applied change | Marks it sent, stores the new version |
| `202` + `status: "quarantined"` | Stored for owner review, not applied | Marks it sent; nothing else to do on the phone |
| `401` | The carrier's session ended | synclane refreshes once; then tries another signed-in member as carrier; else "Sign in to send" |
| `403 device_revoked` | Phone removed from the business | Wipes the business, as in slice 1 |
| `403 access_removed` / `actor_not_on_device` / `permission_denied` | Refused | Shown as failed |
| `410` | Pull cursor no longer valid (§4.8) | Full resync of that entity |
| `412 version_conflict` | Stale master-data edit | The entity's conflict rule (§3.4) |
| `422` | A rule the phone can't fix by retrying | Shown as failed, with the message |
| `429`, `5xx`, no answer | Try later | Retries with back-off, same key |

`409` is never sent (ADR 0001).

## 6. Data model (PostgreSQL)

All tables are tenant tables with `business_id` and an RLS policy in the same migration (ADR 0003).

- `businesses.feed_seq bigint not null default 0`: the business's last feed number.
- `change_feed(business_id, seq bigint, entity text, entity_id uuid, op 'upsert'|'delete', data jsonb, version int, location_id uuid null, actor_user_id, device_id, created_at)`, with primary key `(business_id, seq)`. Insert only, like the audit log.
- `idempotency_keys(business_id, key text, request_hash bytea, status int, body jsonb, actor_user_id, device_id, created_at)`, with primary key `(business_id, key)`.
- `quarantined_commands(id uuid pk, business_id, entity, idempotency_key, body jsonb, actor_user_id, device_id, reason text, occurred_at, received_at, reviewed_at null, reviewed_by null, decision null)`. Reviewing is slice 10.

Slice 1's location and business writes start writing feed rows in this slice, so phones see changes made through the online admin screens too.

## 7. API

All under `/businesses/:bid`, with slice 1's access guard.

| Endpoint | Notes |
|---|---|
| `POST /locations` (`Idempotency-Key`, `X-Actor-Id`) | Existing endpoint. Now idempotent, actor-aware, and writes a feed row. The client sends its own UUIDv7. |
| `PATCH /locations/:id` (same headers) | Existing. A stale `version` is `412` with the current state; the new version is in `ETag`. |
| `PATCH /` (business settings) | Existing. Writes a feed row. |
| `GET /sync/locations/changes?cursor=&limit=` | `{ changes: [{ entityId, type: "upsert"\|"delete", data, version }], nextCursor, hasMore }`. Without a cursor, from the start. `410` as in §4.8. |
| `GET /sync/business/changes?cursor=&limit=` | Same format, for the business row. |
| `GET /sync/status` | The latest feed number and the number of quarantined commands waiting for review (owners only). For the sync screen. |

Idempotency, actor checking and the feed are one shared piece of server code (`SyncWrite`), not repeated in each endpoint. Each later slice's write endpoints use it. Its command path, including quarantine, is tested with a command entity that exists only in the e2e tests, until slice 4 adds the first real command.

The OpenAPI contract documents both headers and every status in §5.

## 8. Mobile

- **Storage:** `DriftSyncStorage(appDatabase)` in shared mode, so a local write and its queued operation commit together (ADR 0001). synclane's own tables (`synclane_*`) live next to ours and have their own migrations.
- **Entities:** `locations` (push and pull) and `business` (pull only), each with an adapter that writes the slice 1 `cached_locations` and `cached_businesses` tables. These tables become the synced copies: the app writes to them directly, then enqueues the operation.
- **Transport:** `DioSyncTransport` on the app's API base URL. `SyncAuthentication.accessToken(businessId)` picks the carrier (§4.1): the person using the app, if they are a member, else another signed-in member. A request builder puts `X-Actor-Id` from the operation's payload into the header.
- **Triggers:** `SyncLaneFlutter` with `connectivity_plus` as the connectivity hint and a 5-minute interval (§4.10). **Sync now** and the connection coming back send at once what was waiting for the network, rather than when its retry delay ends (up to 5 minutes): synclane 1.3 `syncNow(retryNow: true)`. While the app is locked, the business selected last keeps syncing, carried by whoever in it is signed in on the phone.
- **Versions offline:** a location added on the phone and not sent yet has version 0. A change to it waits for the create, and synclane moves it to the version the create gets, so it is still checked against the server's version.
- **Status:** a sync indicator on Home (nothing when everything is sent; a count when changes are waiting; a warning when something failed), the sync screen (§3.3), and pending counts in the business switcher.
- **Writes offline:** the location form in slice 1 currently needs a connection. In this slice it saves locally and queues the change, so an owner can add or rename a location offline.
- **Strings** in en, am and om for every state and error above.

## 9. Error states

| Situation | What the person sees |
|---|---|
| Changes waiting, offline | "3 changes waiting to be sent" on Home and the sync screen |
| Nobody in the business signed in on this phone | "Sign in to send the 3 changes waiting for <business>" |
| Change refused | On the sync screen: what it was, who made it, and why, with Try again and Discard |
| Edit conflict on a location | "<name> was changed on another phone. Your change was not saved." |
| Phone clock far off | Nothing for staff; logged on the server |
| Signing out or forgot PIN with work waiting | "3 changes made on this phone haven't been sent yet. If you continue, they will still be sent when someone from <business> signs in." (§3.5) |
| Phone removed with work waiting | As slice 1, then the business and its unsent work are wiped |

## 10. Acceptance criteria

1. An owner adds and renames a location in airplane mode. Both show at once on that phone. After reconnecting, they are applied once, and another phone shows them after its next sync.
2. A sync request sent twice with the same `Idempotency-Key` (the answer lost the first time) creates one record and one audit row, and both answers are the same. The same key with a different body is `422`.
3. Two owners share a phone and each edits a location offline. After reconnecting, each audit row names its own actor and that phone (slice 1 criterion 5, completed). An `X-Actor-Id` for someone who never signed in on that phone is `403`.
4. A command from an actor who was deactivated while the phone was offline is stored as quarantined, answers `202`, and changes nothing else. A command queued after it still goes through.
5. A stale location edit gets `412`. The phone takes the server's version and tells the person.
6. A phone pulls only business-wide rows and rows for locations its signed-in people may see. When someone gains a location, the next pull is `410`, and after the resync the phone has that location's rows.
7. Writes that commit out of order never make a phone miss a feed row (a concurrency test on the feed counter).
8. Removing a phone wipes that business's unsent work on it, and nothing queued for another business.
9. The sync indicator, the sync screen and the switcher's pending counts are correct in am, om and en, offline and online.
10. The OpenAPI contract is regenerated; CI's drift check, unit tests and e2e tests pass.

### Where each criterion is proven

| # | Status | Evidence |
|---|---|---|
| 1 | Met | Phone: `sync_flow_test.dart` (criterion 1) adds and renames a location offline; both show at once; back online, the create and the rename each reach the server once, the rename based on the version the create got, and the code the server chose replaces the empty one. Another phone's change shows after the next sync (same file). API: `sync.e2e-spec.ts` idempotency. |
| 2 | Met | `sync.e2e-spec.ts`: a repeated create gives one record, one audit row and the same answer; concurrent repeats wait for the first; the same key with another body is `422`. |
| 3 | Met | API: `sync.e2e-spec.ts` records the actor from `X-Actor-Id`, refuses one who never signed in on the phone (`403 actor_not_on_device`), and checks the actor's permissions, not the carrier's. Phone: `sync_flow_test.dart` (criterion 3): two owners on one phone, each change sent with its own `X-Actor-Id`. |
| 4 | Met | `sync.e2e-spec.ts` quarantine: `202`, nothing else changes, and work queued after it goes through. |
| 5 | Met | API: `sync.e2e-spec.ts` versions (`412` with the current state, new version in `ETag`). Phone: `sync_flow_test.dart` (criterion 5): the server's version is kept and the person is told. |
| 6 | Met | API: `sync.e2e-spec.ts` pull filtering, `410` when visibility changes, and the pull for everyone signed in together. Phone: `sync_flow_test.dart` (criterion 6): after a `410`, locations the server no longer sends are removed; `sync_unit_test.dart`: locations not sent yet are kept. |
| 7 | Met | `sync.e2e-spec.ts` feed order: two open transactions, numbers in commit order. |
| 8 | Met | `sync_flow_test.dart` (criterion 8): `device_revoked` wipes the business and its queued work, and another business's queued work stays. |
| 9 | Met | `sync_flow_test.dart` (criterion 9) in am, om and en: the Home indicator, the sync screen offline and after syncing. The switcher's counts, the warning before signing out, and refused changes (reason, Try again, Discard) are in the same file, in English. |
| 10 | Partly | API CI passes. The mobile job needs synclane 1.3.0 and synclane_flutter 1.2.0 on pub.dev first (synclane PR #14; 1.2.0 is waiting for pub.dev's automated publishing to be turned on). |

## 11. Open items (need a decision before or during build)

1. **Members and permissions stay online in this slice.** Syncing them would let an owner manage staff offline. But member rows hold email addresses, which a phone shared with a cashier would then store. Proposal: keep slice 1's online admin with its read-only cache, and revisit in slice 10.
2. **synclane: delete one account's operations.** Decided: `SyncEngine.purgeAccount(accountId)`, merged as synclane 1.2.0 (PR #12). Its release waits for pub.dev's automated publishing to be turned on. A second gap, found while building: **Sync now** didn't send what was waiting for its retry delay. The fix is synclane PR #14 (`retryNow`, synclane 1.3.0, synclane_flutter 1.2.0).
3. **New dependency:** `connectivity_plus`, used only as the "back online" trigger. synclane works without it, but then retries wait for the next app resume or the 5-minute interval.
4. **Background sync** (WorkManager) is left out (§4.10). If interviews show shop phones stay closed for long stretches with work queued, it can be added without changing anything else here.
5. **Slice 1 criterion 4** (`403` on another shop's routes) still waits for the first route limited to one shop, which is slice 3 or 4. §4.7's pull filter is the same rule applied to reads.
