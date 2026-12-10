# Slice 3 — Catalog

- **Status:** Draft for review. The items in §11 need a decision before it is built.
- **Date:** 2026-12-10
- **Decisions used:** D-003, D-004, D-005, D-012, D-024 (ADR 0002), D-028 (ADR 0001), D-031
- **Depends on:** slice 2 (sync engine). **Followed by:** slice 4 (inventory ledger), which counts stock in each product's base unit.

## 1. Goal

An owner can set up the products they sell: each with a base unit, the other units it is bought and sold in (1 carton = 12 bottles), and a price for each unit at each price level (wholesale, retail). This works with no connection, like everything in slice 2. Every phone in the business gets the catalog, and anyone can find a product fast in Amharic, Afaan Oromoo or English.

The catalog is master data (ADR 0001): it is edited, it carries versions, and a stale edit is a conflict. It is the first data that every later slice refers to. Sales and stock lines will copy the name, unit, factor and price they used (ADR 0002), so editing the catalog never changes history.

## 2. Scope

**In:**
- products: name, optional category, optional code (SKU), archive and restore
- units per product: one base unit and any number of other units, each with an integer factor (ADR 0002)
- price levels for the business: Retail and Wholesale to start with, renamed, added or archived by the owner
- prices: one price per product unit per price level, in santim, optional
- categories: a flat list, one optional category per product
- a new permission, `products.manage` (§5)
- syncing all of the above through the slice 2 machinery: pushed from the phone, pulled by every phone in the business
- product search that tolerates the spelling variants Amharic writers use (§4.8)
- screens: Products (list, search, filter by category), the product form, a Prices screen for quick price changes, and Settings for categories and price levels

**Out (later slices or later releases):**
- stock, opening stock, low-stock thresholds (slice 4)
- the sale screen's product picker (slice 5); this slice's search is built so slice 5 can reuse it
- cost prices (§11, item 4)
- product images, brands, barcodes and scanning (§11, items 5 and 6)
- prices that differ by location (§11, item 2)
- importing a catalog from a spreadsheet (§11, item 7)
- price change history screens. The audit log records every change; a screen to browse it is slice 9.

## 3. User flows

### 3.1 Adding a product
1. Almaz opens Products and taps **Add product**.
2. She types the name ("ዘይት 1 ሊትር"), picks a category or leaves it empty, and picks the base unit from a list (bottle). The list holds the common units in her language (§4.3); **Other** lets her type a name.
3. She adds a unit: carton, **1 carton = 12 bottles**.
4. For each unit, the form shows one price field per price level: bottle 95.00 retail, 92.00 wholesale; carton 1,080.00 wholesale, no retail price.
5. She saves. The product shows at once in the list, offline or not, and other phones get it after their next sync.

### 3.2 Changing prices
1. Prices go up. Almaz opens **Prices**: the products, each with its units and one column per price level.
2. She taps a price, types the new one, and moves to the next. Each change is saved and queued as she goes.
3. A manager with `prices.change` but not `products.manage` can use this screen, but can't add products or change units.

### 3.3 Finding a product
Anyone in the business can open Products and search by name or code. Typing "ዘይ" finds it, and so does a spelling with a different letter for the same sound (§4.8). Names in Latin script match regardless of case. The category chips narrow the list.

### 3.4 Archiving
A product no longer sold is archived, never deleted: history refers to it. Archived products are hidden from the list and from search, and a filter shows them for restoring. The same goes for categories, price levels and units.

### 3.5 Edit conflict
Almaz changes the bottle's retail price offline. Meanwhile a manager changes it online. When Almaz's phone syncs, the server's price wins and she is told: "The price of ዘይት 1 ሊትር (bottle, retail) was changed on another phone. Your change was not saved." This is the same rule as locations in slice 2 (ADR 0001: server wins for prices and units).

## 4. Business rules

1. **One catalog per business.** Products, units, categories, price levels and prices belong to the business, not to a location. Every member's phone pulls all of it (§11, item 2 is the per-location question).
2. **Units and factors (ADR 0002):**
   - every product has exactly one base unit, with factor `1000` (thousandths)
   - every other unit has an integer `factor_milli` ≥ 1: 1 carton = 12 bottles is `12000`, and ½ kg when the base unit is kg is `500`
   - the form takes "12" or "0.5" and converts them; more than three decimals is refused
   - unit names are unique within a product, compared case- and spelling-insensitively (§4.8)
   - a unit's factor can be changed. The change is audited with the old and new factors, and the unit keeps its ID. Lines that already used it keep the factor they copied (ADR 0002). This is what "versioned conversions" means in the spec: the snapshot on each line is the history, and the audit log is the record of the change.
   - the base unit can't be archived or given another factor. Changing which unit is the base is allowed only until the product's first stock movement (slice 4 enforces that part); in this slice it is always allowed.
3. **Units list:** the app ships a list of common units with names in all three languages (piece, bottle, packet, carton, sack, kg, gram, litre, metre, dozen, bundle). A unit from the list is stored by its key (`carton`) and shown in each person's language. A unit typed with **Other** is stored as typed and shown as typed.
4. **Price levels:**
   - a new business gets two: Retail and Wholesale, stored by key and shown in each person's language until renamed
   - the owner can rename them, add more (a "Special" level for a regular customer), reorder them, and archive them; at least one stays active
   - at most 5 active levels (§11, item 3)
5. **Prices:**
   - one price per (product unit, price level), an integer number of santim (ADR 0002), ≥ 0
   - a price can be left empty: the sale screen will then ask for it (slice 5)
   - a price is entered as "95" or "95.50"; more than two decimals is refused
   - prices include any tax, as the customer pays them (§11, item 8)
   - prices are a separate synced entity from products, so a price change and a name change never conflict, and `prices.change` alone is enough to change them
   - a price's ID is derived from its unit and level (a name-based UUID), so two phones that set the same price offline write to the same record. The second one to arrive gets `412` and the server's price wins, rather than creating a duplicate.
6. **Names and codes:**
   - a product name is 1–120 characters, trimmed
   - names are not unique: two phones adding "Sugar" offline must not fail. The form warns when an active product already has a name that matches (§4.8), and the person can save anyway.
   - the code (SKU) is optional, up to 20 letters, digits or dashes, unique among the business's active products. A clash is `422 product_code_taken`, shown on the sync screen like any refused change.
7. **Archiving** never deletes. An archived product keeps its units and prices, can be restored, and is still pulled by every phone, because sales and stock history show it.
8. **Search:** names are matched on a normalized copy:
   - Ethiopic letters that are written interchangeably for the same sound are folded together: ሀ/ሐ/ኀ, ሰ/ሠ, አ/ዐ, ጸ/ፀ, with all their vowel forms
   - Latin letters are case- and accent-insensitive
   - a match anywhere in a word counts; matches at the start of the name come first
   - the same normalization is done on the phone (for search) and on the server (for the uniqueness checks above), from one shared table of letters that both sides test against
9. **Permissions** (§5): adding, editing and archiving products, units and categories need `products.manage`; prices need `prices.change`; price levels need `business.owner`. Everyone in the business can see the catalog and its prices.
10. **Audit:** every change records the actor, the device, and the before and after values (slice 1 §4.12), through `SyncWrite` (slice 2).

## 5. Permissions

One new permission. Proposal for the templates (§11, item 1):

| Permission | Owner | Manager | Cashier | Storekeeper |
|---|:-:|:-:|:-:|:-:|
| `products.manage` (products, units, categories) | ● | ● | | |
| `prices.change` (existing) | ● | ● | | |

Both are business-wide in effect, because the catalog is: a person who holds the permission at any of their locations can use it.

## 6. Data model (PostgreSQL)

All tables are tenant tables with `business_id`, an RLS policy in the same migration (ADR 0003), `version int`, `created_at`, `updated_at` and `archived_at null`. IDs are UUIDv7 made on the phone, except prices (§4.5).

- `product_categories(id, business_id, name text, name_norm text, sort int)`
- `products(id, business_id, name text, name_norm text, category_id null, code text null)`, with a unique index on `(business_id, code)` where the code is set and the product is active
- `product_units(id, business_id, product_id, unit_key text null, name text null, factor_milli bigint, is_base bool, sort int)`: exactly one of `unit_key` and `name` is set; one base unit per product with `factor_milli = 1000` (a partial unique index and a check)
- `price_levels(id, business_id, level_key text null, name text null, sort int)`: `retail` and `wholesale` are inserted when a business is created, and by the migration for existing businesses
- `product_prices(id, business_id, product_unit_id, price_level_id, price_santim bigint)`, unique on `(product_unit_id, price_level_id)`

Units are written and pulled with their product, as one record with one version: changing a factor is an edit to the product. Prices, categories and price levels are separate records with their own versions.

## 7. API

All under `/businesses/:bid`, with slice 1's access guard. Every write goes through `SyncWrite` (`Idempotency-Key`, `X-Actor-Id`, `ETag`, `412` with the current state).

| Endpoint | Notes |
|---|---|
| `POST /products`, `PATCH /products/:id` | The product with its units (`units: [...]`). `PATCH` sends the base version. Archiving is `PATCH` with `archived: true`. |
| `PUT /prices/:id` | Creates or changes one price (`productUnitId`, `priceLevelId`, `priceSantim`). Base version `0` means "there is no price yet". `priceSantim: null` clears it. |
| `POST /categories`, `PATCH /categories/:id` | |
| `POST /price-levels`, `PATCH /price-levels/:id` | Owner only. Archiving the last active level is `422 last_price_level`. |
| `GET /sync/products/changes`, `/sync/prices/changes`, `/sync/categories/changes`, `/sync/price-levels/changes` | Slice 2's pull format. Catalog rows are business-wide, so every phone in the business gets them. |

New error codes: `product_code_taken`, `unit_rules` (no base unit, two base units, a factor below 1, a duplicate unit name), `last_price_level`, `price_level_limit`. All are `422`.

## 8. Mobile

- **Drift tables:** `cached_products`, `cached_product_units`, `cached_categories`, `cached_price_levels` and `cached_prices`, with the normalized name stored for search. As with locations, the app writes them and queues the change in one transaction.
- **Entities and order:** a product refers to its category, and a price refers to its product and level. When they are created offline together, synclane sends the referenced record first, and a refused create refuses what depends on it (slice 2 §4.11).
- **Money and quantity input:** one shared helper turns "1,080.50" into santim and "0.5" into thousandths, and back for display (ADR 0002). It's tested on its own, including am and om digit grouping. No `double` is used anywhere.
- **Screens:** Products, the product form, Prices, and Settings → Categories and Settings → Price levels. Home gets a Products entry for everyone in the business.
- **Low-end phones (D-023):** the list is lazy and the search runs in SQLite on the normalized column, not in Dart over every row. Target: 5,000 products, results within 150 ms of each keystroke on a 2 GB phone (criterion 8).
- **Strings** in en, am and om for every screen, error and unit and level name above.

## 9. Error states

| Situation | What the person sees |
|---|---|
| A name that matches an active product | "There is already a product called ዘይት 1 ሊትር." with **Save anyway** |
| A code already used | On the form when it is known on the phone; otherwise on the sync screen: "Code AB-12 is used by another product." |
| A price with three decimals, a factor of 0 | Under the field, before saving |
| A price changed on another phone | "The price of … was changed on another phone. Your change was not saved." |
| A product changed on another phone | "<name> was changed on another phone. Your change was not saved." |
| No permission (the button is hidden; this covers a permission removed while offline) | On the sync screen: refused, with **Discard** |
| Archiving the last price level | The action isn't offered |

## 10. Acceptance criteria

1. An owner adds a product with a base unit, a second unit and prices at two levels in airplane mode. It shows at once. After reconnecting, it is applied once, and another phone shows it after its next sync.
2. A factor change is audited with the old and new values, and the unit keeps its ID. The base unit can't be archived or given another factor (`422 unit_rules`; the form doesn't offer it).
3. A manager with `prices.change` but not `products.manage` can change prices and can't add a product: the app doesn't offer it, and the API answers `403 permission_denied`. A cashier can see products and prices and change neither.
4. A stale price edit gets `412`. The phone keeps the server's price and tells the person.
5. Two phones that set the same unit's price at the same level offline end with one price record. The one that arrives second is told its change wasn't saved.
6. Money and quantity input never uses floating point: "1,080.50" is 108050 santim, "0.5" is 500, and input with too many decimals is refused (unit tests on the helper, in all three languages).
7. Search finds a product written with ሠ when the person types ሰ, and the other folded letters in §4.8. The phone and the server use the same table, and both are tested against it.
8. With 5,000 products, search on the phone returns within 150 ms per keystroke (a benchmark run on a real low-end phone, as with slice 1's PIN hash benchmark).
9. Archived products are hidden from the list and from search, are still pulled, and can be restored.
10. The screens and messages are correct in am, om and en; the OpenAPI contract is regenerated; CI's drift check, unit and e2e tests pass.

## 11. Open items (need a decision before it is built)

1. **Who manages the catalog.** Proposal: a new `products.manage` permission for Owner and Manager; Storekeepers get neither it nor `prices.change`. Should Storekeepers be able to add products, since they receive new goods?
2. **Prices per location.** Proposal: one price list for the whole business in the pilot. Is it common for a Merkato wholesaler's warehouse and its retail shop to charge different prices for the same unit and level? If so, it becomes "a location may override a price", which can be added later without changing this slice's records.
3. **Price levels.** Proposal: Retail and Wholesale to start, up to 5 active levels, renamed and added by the owner only. Is 5 enough, and should a manager be allowed to add one?
4. **Cost price.** Proposal: not in this slice. Cost is entered with opening stock and received goods (slices 4 and 7), where it's known, and only people with `costs.view` see it. Typing a cost on the product form now would be a second, competing source.
5. **Product images.** Proposal: not in the pilot. Images need storage, upload over slow connections, and space on 2 GB phones. Names plus categories are enough to start; interviews (§11 of the product spec) can show whether pictures help staff who don't read well.
6. **Barcodes.** Barcode scanning is in the follow-up release (product spec §9). Proposal: no barcode field until then, so the field and the scanner arrive together.
7. **Getting a catalog in.** A wholesaler may carry 500–2,000 products, and typing them on a phone is slow. Proposal: phone entry only in this slice, with a quick "Save and add another". A spreadsheet import (through a support script in the pilot) can follow if onboarding shows it's needed. Is that acceptable for the first pilot merchants?
8. **Tax.** Proposal: prices are what the customer pays, with tax included, and the pilot calculates no tax (VAT or TOT). Receipts would then not show tax separately. Does any pilot merchant need VAT shown on receipts?
9. **Products per business type** (product spec §2.4: suggested units by profile). Proposal: the same units list for every business type in this slice.
10. **Slice 1 criterion 4** (`403` on another shop's routes) still waits: the catalog is business-wide, so it has no route limited to one shop. Slice 4's stock routes will close it.
