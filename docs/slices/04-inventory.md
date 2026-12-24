# Slice 4 — Inventory ledger

- **Status:** Draft, 2026-12-10. The open items in §11 are proposals; building goes ahead on them unless the product owner changes them.
- **Date:** 2026-12-10
- **Decisions used:** D-006, D-007, D-011, D-016 and D-028 (ADR 0001), D-021, D-023, D-024 (ADR 0002), D-031, D-038 (proposed for this slice, §11)
- **Depends on:** slice 2 (sync engine), slice 3 (catalog: products and their units). **Followed by:** slice 5 (sales), whose sale lines are movements of this ledger.

## 1. Goal

Each location knows how much of each product it has. Stock is never a number someone types over: every change is a **movement** with a kind, a reason, who made it and on which phone, and the balance is the sum of the movements (product spec §5.2). This slice adds the first movements: opening stock, adjustments and stock counts. Sales (slice 5), purchases (slice 7) and transfers (follow-up release) add their own kinds later, on the same ledger.

It works offline. Two phones may sell or adjust the same product before they sync, so stock can go below zero; such balances are flagged until someone counts or adjusts them (D-021).

## 2. Scope

**In:**
- the stock ledger: movements in thousandths of the product's base unit (ADR 0002), per location
- balances per product and location, kept by the server with each movement and pulled by the phones that may see the location
- **opening stock**: what a location has when it starts using Vexon, with an optional cost
- **adjustments**: stock in or out with a reason (damaged, expired, lost, found, correction, other)
- **stock counts**: count some or all products at a location; the differences become movements
- negative and low stock: flagged on Home and on the Stock screen; a low-stock level per product
- the Stock screen (balances at the chosen location, search and filters), the product's movement history, and screens for opening stock, adjustment and count
- quantities entered in any unit of the product (2 cartons = 24 bottles), shown in the units that fit

**Out:**
- sales, purchases and receiving goods (slices 5 and 7); `stock.receive` is used in slice 7
- transfers between locations (D-009, follow-up release)
- batches and expiry dates (§11, item 4)
- stock value reports and cost methods (slice 9). This slice stores the cost entered with opening stock; it doesn't value stock.
- approval of counts and adjustments (§11, item 3)

## 3. User flows

### 3.1 Opening stock
1. Stock → **Opening stock**, at the chosen location.
2. A list of products with a quantity field each, and a unit picker (the base unit first). Typing a quantity and moving down is enough; a cost per unit is optional.
3. **Save** records one opening movement per product with a quantity. A product that already has stock movements at this location is not in the list: it's changed by an adjustment or a count.

### 3.2 Adjustment
1. From a product's stock (or Stock → **Adjust**): in or out, a quantity and unit, a reason, an optional note.
2. Reasons: out — damaged, expired, lost or stolen, own use, correction; in — found, correction. **Other** needs a note.
3. The balance changes at once on this phone and, after sync, on the others.

### 3.3 Stock count
1. Stock → **Count**, at the chosen location: all products, a category, or products picked one by one.
2. For each product, the person types what they counted, in any unit. The app shows the expected quantity only after the count is typed, so it doesn't steer the count.
3. **Finish** shows the differences (more, less, same), then records one count with a movement for each difference.
4. A count started offline, or on a phone that hasn't synced for more than 15 minutes, warns that other phones' sales may be missing from the expected quantities (§4.5).

### 3.4 Negative and low stock
- Home shows "N products below zero" and "N products low" for people with `stock.view` at the location. Tapping either opens the Stock screen with that filter.
- A product's low-stock level is set on the product form (base unit), by people with `products.manage`. It applies at every location. A product is *low* at or below its level and not below zero; below zero is its own flag, so the two counters never count the same product.

### 3.5 History
A product's stock page lists its movements at the location, newest first: kind and reason, quantity in the unit used, who, when, and the balance after. It shows the phone's unsynced movements at the top, marked as waiting.

## 4. Business rules

1. **Quantities** are integer thousandths of the product's base unit (`quantity_milli`), signed: in is positive, out negative. A movement entered in another unit stores that unit, its factor and the quantity typed (ADR 0002 snapshot), so a later factor change never rewrites it. The phone sends the factor it used, and the server applies that one: a carton typed offline as 12 bottles stays 12, even if the carton changed or was archived before the movement arrived. Only the base unit's factor is checked (always 1000).
2. **The ledger is append-only.** A movement is never edited or deleted. A mistake is corrected by another movement (an adjustment with reason *correction*), and the audit log records both.
3. **Balance** = the sum of a product's movements at a location. The server keeps `stock_balances` in the same database transaction as each movement, and a check compares it with the sum (a test and a repair query).
4. **Negative stock** is allowed (D-021). A balance below zero is flagged until a count or adjustment brings it to zero or above.
5. **Counts are differences.** A count line stores what was counted and what the phone showed when that quantity was last typed, not when the count was finished: a sale pulled while the count goes on must not turn into a difference; the movement is the difference (counted − expected). Differences add up correctly whatever order phones sync in: a sale synced later still takes its units off. What it can't see is a sale another phone made but hadn't synced when the count was taken; hence the warning in §3.3 step 4.
6. **Opening stock** is a movement of kind `opening`, at most one per product and location. A second one is refused (`409 opening_exists`) and the app offers an adjustment instead.
7. **Cost** (opening stock only, optional): santim per unit typed, stored with the movement. Typed by people with `prices.change`; shown only to people with `costs.view` (slice 1 §5), so the server leaves it out of every other answer.
8. **Archived products** keep their stock and history; they can't get new opening stock but can be adjusted and counted (to bring them to zero).
9. **Offline:** movements are commands (ADR 0001): written with the outbox in one local transaction, applied once by the server (idempotent on the ID), and quarantined for owner review if the person lost the permission meanwhile (slice 2 §4.10).
10. **Freshness:** the Stock screen shows when this location's balances were last pulled.

## 5. Permissions

No new permissions: slice 1 defined them. All are per location.

| Permission | Owner | Manager | Cashier | Storekeeper |
|---|:-:|:-:|:-:|:-:|
| `stock.view`: balances, history, negative and low stock | ● | ● | ● | ● |
| `stock.adjust`: adjustments and opening stock | ● | ● | | ● |
| `stock.count`: counts | ● | ● | | ● |
| `products.manage`: the low-stock level | ● | ● | | |

A movement at a location needs the permission at that location. Balances are pulled only for locations where someone signed in on the phone has `stock.view`; the rest of the location's data still comes.

## 6. Data model (PostgreSQL)

Tenant tables with `business_id` and an RLS policy in the same migration (ADR 0003). IDs are UUIDv7 made on the phone.

- `products` gains `low_stock_milli bigint null`.
- `stock_movements(id, business_id, location_id, product_id, kind, reason null, quantity_milli bigint, product_unit_id, unit_key text null, unit_name text null, factor_milli bigint, entered_milli bigint, unit_cost_santim bigint null, note text null, count_id null, balance_milli bigint, balance_version int, actor_user_id, device_id, occurred_at, created_at)`. `kind` is `opening`, `adjustment` or `count` (later: `sale`, `purchase`, `transfer_out`, `transfer_in`, `return`). Unique `(location_id, product_id)` where `kind = 'opening'`. Unique `(location_id, product_id, balance_version)`, which is also the order of the history; `balance_milli` is the balance after the movement (§3.5).
- `stock_counts(id, business_id, location_id, scope, category_id null, note, actor_user_id, device_id, started_at, finished_at, created_at)` and `stock_count_lines(count_id, product_id, counted_milli, expected_milli, product_unit_id, entered_milli)`.
- `stock_balances(business_id, location_id, product_id, quantity_milli bigint, version int, updated_at)`, primary key `(location_id, product_id)`. Written only by the server, with each movement; each movement raises `version` by one, and the movement stores the version it produced (`stock_movements.balance_version`).

## 7. API

Under `/businesses/:bid`, with the access guard. Writes go through `SyncWrite` as commands (`Idempotency-Key`, `X-Actor-Id`).

| Endpoint | Notes |
|---|---|
| `POST /stock/movements` | One opening or adjustment movement. Answers the balance and its `version` after it (§8). Without the permission at its location it's quarantined (`202`, as every command). `400` for a missing reason, a reason that doesn't fit the direction, Other without a note, or a zero quantity; `409 opening_exists`; `422 unit_not_found`, `unit_factor` (a base unit that isn't 1000), `product_not_found`, `product_archived` (opening only), `quantity_precision` (finer than a thousandth of the base unit), `quantity_too_large`. |
| `POST /stock/counts` | A count with its lines; creates one `count` movement per line that differs, and answers the balance versions. `422 product_not_found`, `unit_not_found`, `unit_factor`, `duplicate_product` (a product on two lines), and the quantity errors above. |
| `GET /stock/movements?locationId&productId&before` | History, 50 at a time, online. |
| `GET /sync/stock-balances/changes` | Slice 2's pull format, filtered to locations with `stock.view`. |
| `PATCH /products/:id` | Existing; gains `lowStockMilli`. |

## 8. Mobile

- **Drift:** `cached_stock_balances` (pulled, each with its `version`) and `stock_movements` (written here, pushed as commands). The server answers each pushed movement with the balance version it produced. The balance shown is the pulled balance plus this phone's movements that it doesn't include yet: those not yet confirmed, and those confirmed with a version above the pulled one. No movement is left out, whatever order pushes and pulls finish in, and none is counted twice once its answer has arrived. One case shows a movement twice for a while: the server applied it but its answer was lost, and a pull brought the new balance first. The retry gets the stored answer (idempotent) and the balance corrects itself.
- History is read online (`GET /stock/movements`), with the phone's unsynced movements on top, each with the balance after it. When one of them is sent while the page is open, the history is read again, so the movement stays in the list. Offline, only those are shown, with a note.
- **Quantity input** reuses slice 3's helper: "2.5" cartons → 30 000 thousandths of a bottle for a factor of 12. A unit picker per line.
- **Screens:** Stock (balances at the chosen location, search, filters below zero / low / all, freshness), product stock page with history, Opening stock, Adjust, Count (with the difference summary). Home gets a Stock entry and the two counters.
- **Low-end phones:** the Stock list is paged like Products (100 at a time) and searched in SQLite. Target: 5,000 products at a location, the list and search as fast as slice 3's.
- **Strings** in en, am and om.

## 9. Error states

| Situation | What the person sees |
|---|---|
| No permission at this location | The action isn't offered; if it changed meanwhile, the movement is quarantined and the owner sees it |
| Opening stock already entered | "This product already has opening stock here. Use Adjust." |
| Quantity 0 | "Enter a quantity." |
| Reason Other without a note | "Add a note for Other." |
| Count on stale data | "This phone last synced N min ago. Other phones' sales may be missing. Sync first?" with **Sync** and **Count anyway** |
| History offline | "Connect to see the full history." and the phone's own movements |

## 10. Acceptance criteria

1. A storekeeper enters opening stock for 20 products at one shop in under 3 minutes, some in cartons; balances show in base units and in the units that fit.
2. An adjustment out (damaged) and one in (found) change the balance on this phone at once and on another phone after sync; the history shows both with reason, person and phone.
3. Two phones offline adjust the same product; after both sync, the balance is the sum of both, and a balance below zero is flagged on Home.
4. A count of 10 products records only the differences; after another phone syncs an earlier sale, the balance is still correct (§4.5).
5. A second opening stock for the same product and location is refused, offline too after sync, and the app offers Adjust.
6. A cashier sees stock but can't adjust or count; a storekeeper assigned to one shop can't move stock at another: the server quarantines the movement or count (`202`) and the owner sees it.
7. The server's balances equal the sum of the movements for every product and location after the e2e run.
8. Changing a product's unit factor doesn't change any existing movement or balance, nor one made offline before the change and sent after it.
9. Low stock: a product below its level appears in "low" on Home and in the Stock filter.
10. The Stock list and search with 5,000 products stay within slice 3's targets.
11. Every screen and message in am, om and en.

## 11. Open items — proposals (2026-12-10)

The product owner asked not to wait for answers. These stand unless changed:

1. **Receiving without a purchase record** (product spec §10 item 13): not in this slice. Until slice 7, received goods are entered as an adjustment in with reason *correction* and a note, or by opening stock for new products.
2. **Opening stock** (item 16): typed on the phone, product by product, per location, with an optional cost. No spreadsheet import.
3. **Count approval** (item 17): no approval in the pilot. Counts and adjustments are recorded with person and phone; large differences show in the audit log, and an "unusual adjustments" alert is slice 9.
4. **Batches and expiry** (item 14): not in the pilot.
5. **Damaged, expired and lost** (item 15): tracked as adjustment reasons, so reports can separate them (slice 9).
6. **Low-stock level:** one per product for the whole business; per-location levels later if pilots ask.
7. **History** is read online, not pulled, to keep phones light (D-023).
