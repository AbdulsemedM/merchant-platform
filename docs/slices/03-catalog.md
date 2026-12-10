# Slice 3 — Catalog

- **Status:** Open items answered on 2026-12-10 (§11). Ready to build.
- **Date:** 2026-12-10
- **Decisions used:** D-003, D-004, D-005, D-012, D-024 (ADR 0002), D-028 (ADR 0001), D-031, D-032 to D-035 (made for this slice, §11)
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
- prices that differ by location, for a business that turns it on (§4.5)
- an optional sales tax for the business, and products exempt from it (§4.11). Sales and receipts use it in slice 5.
- categories: a flat list, one optional category per product
- a new permission, `products.manage` (§5)
- syncing all of the above through the slice 2 machinery: pushed from the phone, pulled by every phone in the business
- product search that tolerates the spelling variants Amharic writers use (§4.8)
- screens: Products (list, search, filter by category), the product form with **Save and add another**, a Prices screen for quick price changes, and Settings for categories, price levels, prices by location and tax

**Out (later slices or later releases):**
- stock, opening stock, low-stock thresholds (slice 4)
- the sale screen's product picker (slice 5); this slice's search is built so slice 5 can reuse it
- cost prices: entered with opening stock and received goods (slices 4 and 7)
- product images, brands, barcodes and scanning (§11, items 5 and 6)
- importing a catalog from a spreadsheet: products are typed on the phone (§11, item 7)
- price change history screens. The audit log records every change; a screen to browse it is slice 9.

## 3. User flows

### 3.1 Adding a product
1. Almaz opens Products and taps **Add product**.
2. She types the name ("ዘይት 1 ሊትር"), picks a category or leaves it empty, and picks the base unit from a list (bottle). The list holds the common units in her language (§4.3); **Other** lets her type a name.
3. She adds a unit: carton, **1 carton = 12 bottles**.
4. For each unit, the form shows one price field per price level: bottle 95.00 retail, 92.00 wholesale; carton 1,080.00 wholesale, no retail price.
5. She saves, or taps **Save and add another** to start the next product with the same category and units. The product shows at once in the list, offline or not, and other phones get it after their next sync.

### 3.2 Changing prices
1. Prices go up. Almaz opens **Prices**: the products, each with its units and one column per price level.
2. She taps a price, types the new one, and moves to the next. Each change is saved and queued as she goes.
3. A manager with `prices.change` but not `products.manage` can use this screen, but can't add products or change units.
4. If the business has **Prices differ by location** turned on, the screen starts with a location picker. **All locations** edits the business prices. A location shows its own prices, and where it has none, the business price in grey. Typing a price there sets that location's own price; clearing it goes back to the business price.

### 3.3 Finding a product
Anyone in the business can open Products and search by name or code. Typing "ዘይ" finds it, and so does a spelling with a different letter for the same sound (§4.8). Names in Latin script match regardless of case. The category chips narrow the list.

### 3.4 Archiving
A product no longer sold is archived, never deleted: history refers to it. Archived products are hidden from the list and from search, and a filter shows them for restoring. The same goes for categories, price levels and units.

### 3.5 Edit conflict
Almaz changes the bottle's retail price offline. Meanwhile a manager changes it online. When Almaz's phone syncs, the server's price wins and she is told: "The price of ዘይት 1 ሊትር (bottle, retail) was changed on another phone. Your change was not saved." This is the same rule as locations in slice 2 (ADR 0001: server wins for prices and units).

## 4. Business rules

1. **One catalog per business.** Products, units, categories, price levels and business prices belong to the business, not to a location, and every member's phone pulls them. Location prices (§4.5) belong to their location.
2. **Units and factors (ADR 0002):**
   - every product has exactly one base unit, with factor `1000` (thousandths)
   - every other unit has an integer `factor_milli` ≥ 1: 1 carton = 12 bottles is `12000`, and ½ kg when the base unit is kg is `500`
   - the form takes "12" or "0.5" and converts them; more than three decimals is refused
   - unit names are unique within a product, compared case- and spelling-insensitively (§4.8)
   - a unit's factor can be changed. The change is audited with the old and new factors, and the unit keeps its ID. Lines that already used it keep the factor they copied (ADR 0002). This is what "versioned conversions" means in the spec: the snapshot on each line is the history, and the audit log is the record of the change.
   - the base unit can't be archived or given another factor, and it stays the base unit. Making another unit the base would mean re-expressing every factor in integers, and later every stored quantity (changed during build). A product whose base unit is wrong is archived and added again; before slice 4 there is no stock to move.
3. **Units list:** the app ships a list of common units with names in all three languages (piece, bottle, packet, carton, sack, kg, gram, litre, metre, dozen, bundle). A unit from the list is stored by its key (`carton`) and shown in each person's language. A unit typed with **Other** is stored as typed and shown as typed.
4. **Price levels:**
   - a new business gets two: Retail and Wholesale, stored by key and shown in each person's language until renamed
   - the owner can rename them, add more (a "Special" level for a regular customer), reorder them, and archive them; at least one stays active
   - at most 5 active levels (§11, item 3)
5. **Prices:**
   - one price per (product unit, price level), an integer number of santim (ADR 0002), ≥ 0
   - a price can be left empty: the sale screen will then ask for it (slice 5)
   - a price is entered as "95" or "95.50"; more than two decimals is refused
   - with no tax set, a price is what the customer pays. With a tax, the setting says whether prices include it (§4.11).
   - prices are a separate synced entity from products, so a price change and a name change never conflict, and `prices.change` alone is enough to change them
   - a price's ID is derived from its unit, level and location (a name-based UUID), so two phones that set the same price offline write to the same record. The second one to arrive gets `412` and the server's price wins, rather than creating a duplicate.
   - **prices by location (D-033):** each business chooses. The setting **Prices differ by location** is off by default, and then every location uses the business prices. When the owner turns it on, a location can have its own price for a unit and level, which replaces the business price at that location. Clearing it goes back to the business price. Turning the setting off again keeps the location prices but stops using them, so turning it back on brings them back.
   - which price applies at a location: its own price if the setting is on and it has one, else the business price, else none (the sale screen asks)
6. **Names and codes:**
   - a product name is 1–120 characters, trimmed
   - names are not unique: two phones adding "Sugar" offline must not fail. The form warns when an active product already has a name that matches (§4.8), and the person can save anyway.
   - the code (SKU) is optional, up to 20 letters, digits or dashes, unique among the business's active products. A clash is `422 product_code_taken`, shown on the sync screen like any refused change.
7. **Archiving** never deletes. An archived product keeps its units and prices, can be restored, and is still pulled by every phone, because sales and stock history show it.
8. **Search:** names are matched on a normalized copy:
   - Ethiopic letters that are written interchangeably for the same sound are folded together: ሀ/ሐ/ኀ, ሰ/ሠ, አ/ዐ, ጸ/ፀ, with all their vowel forms. In the ሀ and አ families the first and fourth forms are one sound too (ሀ/ሃ, አ/ኣ), so they fold together.
   - Latin letters are case- and accent-insensitive
   - a match anywhere in a word counts; matches at the start of the name come first
   - the same normalization is done on the phone (for search and the name warning) and on the server (for unit names, §4.2). Both are tested against one list of cases, `packages/name-search/cases.json`.
9. **Permissions** (§5): adding, editing and archiving products, units and categories need `products.manage`; business prices need `prices.change` business-wide; a location's own prices need `prices.change` at that location; price levels, prices by location and tax need `business.owner`. Everyone in the business can see the catalog, the business prices, and the prices of the locations they may see.
10. **Audit:** every change records the actor, the device, and the before and after values (slice 1 §4.12), through `SyncWrite` (slice 2).
11. **Tax (D-034):** off by default. The owner can turn on one tax for the business:
    - its name, as it should appear on receipts ("VAT")
    - its rate, a percentage with up to two decimals, stored in basis points (15% is `1500`). The app ships no rates: the owner enters the rate their registration gives them.
    - whether prices include it. The default is yes: prices are what the customer pays. Otherwise the tax is added on top at the sale.
    - products are taxed by default; a product can be marked **Tax exempt**
    - this slice stores the setting and the flag, and the Prices screen and product form show "incl. VAT" or "+ VAT" next to prices. Slice 5 calculates the tax on each sale (rounding as ADR 0002), copies the rate onto each line, and shows it on receipts. Changing the rate never changes completed sales.

## 5. Permissions

One new permission (D-032). The templates give it to Owner and Manager. Any other person can be given it, or `prices.change`, through a personal permission change (slice 1 §4.7): a storekeeper who receives new goods, for example.

| Permission | Owner | Manager | Cashier | Storekeeper |
|---|:-:|:-:|:-:|:-:|
| `products.manage` (products, units, categories) | ● | ● | | |
| `prices.change` (existing) | ● | ● | | |

- `products.manage` works on the whole catalog, because the catalog is shared: a person who holds it at any of their locations can use it.
- `prices.change` follows the price's scope. Business prices apply at every location, so they need it business-wide (an owner, or a business-wide role or change that includes it). A location's own prices need it at that location. A manager assigned to one shop can therefore change prices only for that shop, and only when the business uses prices by location.

## 6. Data model (PostgreSQL)

New tables are tenant tables with `business_id`, an RLS policy in the same migration (ADR 0003), `version int`, `created_at`, `updated_at` and `archived_at null`. IDs are UUIDv7 made on the phone, except prices (§4.5).

- `businesses` gains `prices_per_location bool not null default false`, `tax_name text null`, `tax_rate_bp int null` and `tax_included bool not null default true`. A tax is on when `tax_name` and `tax_rate_bp` are set.

- `product_categories(id, business_id, name text, sort int)`
- `products(id, business_id, name text, category_id null, code text null, tax_exempt bool not null default false)`, with a unique index on `(business_id, code)` where the code is set and the product is active
- `product_units(id, business_id, product_id, unit_key text null, name text null, factor_milli bigint, is_base bool, sort int)`: exactly one of `unit_key` and `name` is set; one base unit per product with `factor_milli = 1000` (a partial unique index and a check)
- `price_levels(id, business_id, level_key text null, name text null, sort int)`: `retail` and `wholesale` are inserted when a business is created, and by the migration for existing businesses
- `product_prices(id, business_id, product_unit_id, price_level_id, location_id null, price_santim bigint)`, unique on `(product_unit_id, price_level_id, location_id)` with `nulls not distinct`. A null `location_id` is the business price.

Units are written and pulled with their product, as one record with one version: changing a factor is an edit to the product. Prices, categories and price levels are separate records with their own versions. The server stores no normalized names: only the phone searches, and it keeps its own.

## 7. API

All under `/businesses/:bid`, with slice 1's access guard. Every write goes through `SyncWrite` (`Idempotency-Key`, `X-Actor-Id`, `ETag`, `412` with the current state).

| Endpoint | Notes |
|---|---|
| `POST /products`, `PATCH /products/:id` | The product with its units (`units: [...]`). `PATCH` sends the base version. Archiving is `PATCH` with `archived: true`. |
| `PUT /prices/:id` | Creates or changes one price (`productUnitId`, `priceLevelId`, `locationId` or null, `priceSantim`). Base version `0` means "there is no price yet". `priceSantim: null` clears it. A location price for a location where the actor lacks `prices.change` is `403`: the first write limited to one location, which closes slice 1 criterion 4. |
| `POST /categories`, `PATCH /categories/:id` | |
| `POST /price-levels`, `PATCH /price-levels/:id` | Owner only. Archiving the last active level is `422 last_price_level`. |
| `PATCH /` (business settings) | Existing. Gains `pricesPerLocation` and `tax: { name, rateBp, included }` (`null` turns it off), owner only, pulled through the business feed. These stay online, like the lock time. |
| `GET /sync/products/changes`, `/sync/prices/changes`, `/sync/categories/changes`, `/sync/price-levels/changes` | Slice 2's pull format. Business-wide rows go to every phone in the business; a location price goes only to phones that may see its location (slice 2 §4.7). |

New error codes, all `422`: `product_code_taken`; `unit_rules`, with `details.rule` one of `one_base_unit`, `base_factor`, `base_archived`, `base_changed`, `unit_missing`, `duplicate_unit`, `duplicate_id`; `category_not_found`; `price_id_mismatch`, `unit_not_found`, `price_level_not_found`, `location_not_found`; `last_price_level`; `price_level_limit`. A tax with a rate outside 0–100% is refused by validation (`400`); the settings are changed online.

## 8. Mobile

- **Drift tables:** `cached_products`, `cached_product_units`, `cached_categories`, `cached_price_levels` and `cached_prices`, with the normalized name stored for search. As with locations, the app writes them and queues the change in one transaction.
- **Entities and order:** a product refers to its category, and a price refers to its product and level. When they are created offline together, synclane sends the referenced record first, and a refused create refuses what depends on it (slice 2 §4.11).
- **Money and quantity input:** one shared helper turns "1,080.50" into santim and "0.5" into thousandths, and back for display (ADR 0002). It's tested on its own, including am and om digit grouping. No `double` is used anywhere.
- **Screens:** Products, the product form, Prices, and Settings → Categories, Settings → Price levels, and Settings → Prices and tax (owners: prices by location, the tax). Home gets a Products entry for everyone in the business.
- **Business settings:** `cached_businesses` gains the price and tax settings, written by the business adapter from the pull, as with the lock time.
- **Low-end phones (D-023):** the list is lazy and the search runs in SQLite on the normalized column, not in Dart over every row. Products are read 100 at a time, and the next 100 as the person scrolls near the end: reading all 5,000 with their units took 285 ms on a desktop, against 14 ms for a page. Target: 5,000 products, results within 150 ms of each keystroke on a 2 GB phone (criterion 8).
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
| A location price where the person no longer has `prices.change` | On the sync screen: refused, with **Discard** |
| A tax rate above 100% or with three decimals | Under the field, before saving |

## 10. Acceptance criteria

1. An owner adds a product with a base unit, a second unit and prices at two levels in airplane mode. It shows at once. After reconnecting, it is applied once, and another phone shows it after its next sync.
2. A factor change is audited with the old and new values, and the unit keeps its ID. The base unit can't be archived, given another factor or replaced (`422 unit_rules`; the form doesn't offer it).
3. A manager with `prices.change` but not `products.manage` can change prices and can't add a product: the app doesn't offer it, and the API answers `403 permission_denied`. A cashier can see products and prices and change neither.
4. A stale price edit gets `412`. The phone keeps the server's price and tells the person.
5. Two phones that set the same unit's price at the same level offline end with one price record. The one that arrives second is told its change wasn't saved.
6. Money and quantity input never uses floating point: "1,080.50" is 108050 santim, "0.5" is 500, and input with too many decimals is refused (unit tests on the helper, in all three languages).
7. Search finds a product written with ሠ when the person types ሰ, and the other folded letters in §4.8. The phone and the server use the same table, and both are tested against it.
8. With 5,000 products, search on the phone returns within 150 ms per keystroke (a benchmark run on a real low-end phone, as with slice 1's PIN hash benchmark).
9. Archived products are hidden from the list and from search, are still pulled, and can be restored.
10. With prices by location on, a location's own price replaces the business price there, and clearing it goes back to the business price. Turning the setting off keeps location prices but stops using them. A phone pulls location prices only for locations its people may see.
11. A manager assigned to one shop can change that shop's prices and gets `403` for another shop's (slice 1 criterion 4) and for business prices.
12. The owner sets a tax (name, rate, included or not). It is pulled by every phone, shown next to prices, and a product marked tax exempt shows no tax. A rate with three decimals, or above 100%, is refused.
13. The screens and messages are correct in am, om and en; the OpenAPI contract is regenerated; CI's drift check, unit and e2e tests pass.

### Where each criterion is proven

| # | Status | Evidence |
|---|---|---|
| 1 | Met | Phone: `catalog_flow_test.dart` (criterion 1) adds a product offline with a bottle, a carton of 12 and prices at two levels; it shows at once; back online, the product and then each price reach the server once, and a second phone shows it after its sync. API: `catalog.e2e-spec.ts` (criterion 1), once per key and on another phone. |
| 2 | Met | API: `catalog.e2e-spec.ts` (criterion 2) audits a factor change with the unit's id kept, and refuses changing, archiving or replacing the base unit (`422 unit_rules`); `units.spec.ts` covers each rule. Phone: `catalog_flow_test.dart` (criterion 2), the form offers neither. |
| 3 | Met | API: `catalog.e2e-spec.ts` (criterion 3), `403 permission_denied` for product writes without `products.manage`, prices allowed; a cashier changes neither. Phone: `catalog_flow_test.dart` (criterion 3), no Add product and a read-only form, prices changed on the form and the Prices screen, and only price writes sent; a cashier sees prices and has nothing to save. |
| 4 | Met | API: `catalog.e2e-spec.ts` (criteria 4 and 5), `412` with the current price. Phone: `catalog_flow_test.dart` (criterion 4), the server's price is kept and the person told, with product, unit and level. |
| 5 | Met | API: `catalog.e2e-spec.ts` (criteria 4 and 5), one record under the derived id, the second `412`. Phone: `catalog_flow_test.dart` (criterion 5), sent with `If-Match: 0`, one record kept, the person told; `catalog_unit_test.dart` checks the phone derives the server's ids. |
| 6 | Met | `catalog_unit_test.dart`: "1,080.50" is 108050, "0.5" is 500, more decimals refused, digit grouping the same as intl's for en and am, and om's. `catalog_flow_test.dart` (criteria 6 and 13) types prices in am, om and en, and refuses three decimals on the form and the Prices screen. |
| 7 | Met | `packages/name-search/cases.json` is tested by the API (`name-search.spec.ts`) and the phone (`catalog_unit_test.dart`). `catalog_flow_test.dart` (criterion 7): typing ሰ finds ሠ, Latin case and accents ignored, codes found. |
| 8 | Partly met | `benchmark/search_core.dart` times each keystroke over 5,000 products: 14 ms at most on a desktop (`search_benchmark_test.dart`). Still to do: `flutter run --profile -t benchmark/search_benchmark.dart` on a 2 GB phone. |
| 9 | Met | Phone: `catalog_flow_test.dart` (criterion 9), hidden from the list and from search, shown by the filter, restored and sent. |
| 10 | Met | API: `catalog.e2e-spec.ts` (criteria 10 and 11), location prices only to phones that may see the location. Phone: `catalog_flow_test.dart` (criterion 10), the owner turns the setting on, a location price replaces the business price there, clearing goes back to it; `catalog_unit_test.dart` (PriceBook), turning the setting off keeps location prices and stops using them. |
| 11 | Met | API: `catalog.e2e-spec.ts` (criteria 10 and 11), a shop manager changes that shop's prices and gets `403` for another shop's and for business prices. |
| 12 | Met | API: `catalog.e2e-spec.ts` (criterion 12), stored, pulled, exempt products. Phone: `catalog_flow_test.dart` (criterion 12), rates with three decimals or above 100% refused, the tax shown next to prices but not for an exempt product, and pulled by a second phone. |
| 13 | Met | `catalog_flow_test.dart` (criteria 6 and 13) in am, om and en; `arb_parity_test.dart`. The OpenAPI contract is regenerated (PR #21). Migration from schema 3: `migration_test.dart`. CI: API and mobile jobs. |

## 11. Decisions (2026-12-10)

Answered by the product owner:

1. **Who manages the catalog (D-032):** a permission, `products.manage`. The templates give it to Owner and Manager, and an owner can give it to anyone else, such as a storekeeper, through personal permission changes.
2. **Prices per location (D-033):** each business chooses. One price list is the default; a business can turn on prices by location (§4.5).
4. **Cost price:** not in this slice. Cost is entered with opening stock and received goods (slices 4 and 7), and only people with `costs.view` see it.
7. **Getting a catalog in:** typed on the phone, with **Save and add another**. No spreadsheet import for now.
8. **Tax (D-034):** an option for each business: one tax, its rate, and whether prices include it, with products marked exempt (§4.11).

Not answered, so the proposals stand (D-035). Each can change before or during the build:

3. **Price levels:** Retail and Wholesale to start, up to 5 active, renamed and added by the owner only.
5. **Product images:** not in the pilot.
6. **Barcodes:** no barcode field until scanning arrives (follow-up release).
9. **Units by business type:** the same units list for every business type.

And:

10. **Slice 1 criterion 4** (`403` on another shop's routes) is closed by location prices (criterion 11).
