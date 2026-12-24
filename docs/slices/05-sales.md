# Slice 5 — Sales

- **Status:** Ready to build. On 2026-12-24 the product owner left the decisions in §11 to the builder, so the proposals stand; any of them can still change.
- **Date:** 2026-12-24
- **Decisions used:** D-002, D-005, D-007, D-011, D-016 and D-028 (ADR 0001), D-018, D-021, D-023, D-024 (ADR 0002), D-029, D-031, D-033, D-034, D-039 (§11)
- **Depends on:** slice 3 (prices, tax setting), slice 4 (stock ledger). **Followed by:** slice 6 (customers and credit), which lets a sale be paid later.

## 1. Goal

A cashier sells from the phone, with or without a connection: picks products, sees the price of each, takes payment, and gives a receipt. The sale takes the goods off the location's stock and can never be lost, doubled, or changed afterwards.

A completed sale is a fact: the goods and the money have changed hands before the server hears about it. So the server never refuses a sale because something in the catalog changed meanwhile. It records what happened, as it happened.

## 2. Scope

**In:**
- selling at one location: a cart with products, units, quantities and prices
- choosing the price level (Retail, Wholesale, …), typing a price where none is set
- changing a line's price and giving a discount, for people allowed to
- the business's tax (D-034), calculated on each line
- payment in full, by one or more methods: cash (with change), telebirr, CBE Birr, bank transfer, other. Recorded, not integrated (D-018).
- sale numbers that never clash offline (`MK1-D03-000123`)
- a receipt to share as an image or text
- the list of sales, a sale's page, and returns (all or part of a sale)
- the owner's review of quarantined sales, returns and stock movements (§11, item 1)

**Out:**
- credit, partial payment and customers (slice 6). Until then every sale is paid in full.
- printing on a Bluetooth printer, and barcode scanning (follow-up release)
- several open carts at once, and quotations
- profit on a sale, and daily reports (slice 9); opening and closing cash (slice 8)
- telebirr and bank integrations

## 3. User flows

### 3.1 Selling
1. Home → **Sell**. The location is the one last used, among those that can sell (D-029) where the person has `sales.create`. The price level is the one last used on this phone.
2. Products are listed as on the Products screen, with the price and the stock here. Tapping one adds 1 of its unit; tapping again adds another. Searching works as in slice 3 (§4.8).
3. The cart bar at the bottom shows the number of items and the total. Opening it lists the lines: unit, quantity, price, line total. Each can be changed or removed.
4. A product with no price at this level and location asks for one before it's added.
5. A line that takes stock below zero says "3 left here" and is not blocked (D-021).
6. **Pay** → the amount due, in large type. Cash is preselected: typing what the customer gave shows the change. **Add payment** splits it across methods. **Complete** is enabled when the payments cover the total.
7. The sale is saved on the phone, the stock changes at once, and the receipt opens with **Share** and **New sale**.

Selling one item for the exact cash takes four taps from Home: **Sell**, the product, **Pay**, **Complete**.

### 3.2 An unfinished cart
The cart is saved on the phone as it changes, one per person and location. The app locking, closing or the phone restarting doesn't lose it. If a price changed since, the cart shows the new price and says so; nothing changes in it silently.

### 3.3 Discount and price change
With `sales.discount`: tapping a line's price changes it for this sale, and **Discount** on the cart takes an amount or a percentage off the total. Both ask for an optional reason. The receipt shows the discount.

### 3.4 Receipt
Business name, address and TIN if set, location, sale number, date and time in the person's calendar, cashier, lines, discount, tax, total, payments and change. In the language of the phone. Shared through Android's share sheet as an image (for Telegram and WhatsApp) or as text.

### 3.5 Sales and returns
1. Home → **Sales**: this phone's sales first, including those not sent yet, then the server's when connected. Search by number; filter by day.
2. A sale's page shows its receipt, payments, and any returns.
3. **Return** (with `sales.return`): choose lines and quantities, whether the goods go back to stock, how the money is given back, and a reason. Returning everything is how a sale entered by mistake is cancelled.

### 3.6 Reviewing what was held back
When someone lost their permission or was deactivated while their phone was offline, their sales are quarantined (slice 2 §4.3). The owner sees "N to review" on Home, opens each one, and chooses **Accept** (it's recorded as it was made) or **Dismiss** (with a reason; it stays in the log).

## 4. Business rules

### 4.1 Recording
1. **A sale is one command.** Its lines, payments and stock movements are sent together and recorded in one transaction, or not at all. It's applied once (idempotent on the ID).
2. **Append-only.** A completed sale is never edited or deleted. A mistake is corrected by a return.
3. **Snapshots.** Each line stores the product name, unit, factor, list price, price charged, tax rate and price level as they were on the phone. Later catalog changes never touch it.
4. **What the server checks:** that the arithmetic is right, that the payments equal the total, and that the products, units and location belong to the business. It does **not** compare with today's catalog: a changed price or factor, an archived product or unit, or a location that can no longer sell doesn't refuse a sale already made.
5. **Refusals** (`422`) are therefore only for requests no correct phone sends. The sync screen shows them, and the sale stays on the phone.

### 4.2 Money (ADR 0002: integers, half-up)
1. **Line amount** = price × quantity ÷ 1000, in the unit sold, rounded half-up to the santim.
2. **Discount on the sale** is one amount in santim; a percentage is converted to an amount when it's typed. It's spread over the lines in proportion to their amounts, rounding down, and the santim left over go one each to the lines with the largest remainders (the earlier line first when equal). The parts always add up to the discount. It can't be more than the sum of the lines.
3. **Tax**, on each line's amount after discount, with rate `r` in basis points, rounded half-up:
   - prices include tax: tax = amount × r ÷ (10000 + r); the line total is the amount
   - tax added on top: tax = amount × r ÷ 10000; the line total is the amount plus the tax
   - an exempt product, or a business with no tax: 0
4. **Sale total** = the sum of the line totals. The tax shown is the sum of the lines' tax. Nothing is rounded again, and there is no rounding to whole Birr.
5. **Payments** add up to exactly the total. Cash also stores what was given; the change is given − cash amount.
6. The phone and the server use the same rules and are tested against one list of cases, `packages/sale-math/cases.json`, as name search is.

### 4.3 Prices
1. The price is the location's own if the business uses prices by location and it has one, else the business price, at the chosen level (slice 3 §4.5).
2. **No price set:** anyone with `sales.create` types one. It applies to this sale only.
3. **Changing a price that is set**, up or down, and giving a discount need `sales.discount`. A sale with either, from someone without it, is quarantined whole.
4. The server also stores the list price it had when the sale arrived if it differs from the phone's, so the owner can see a sale made on an old price.

### 4.4 Stock
1. Each line makes one movement of kind `sale` in the ledger (slice 4), out of the sale's location, with its ID derived from the line's. Two lines of one product make two movements.
2. Movements are applied in product order, so two sales never wait for each other in a circle.
3. Returned goods that go back to stock make a movement of kind `return`. Goods that don't (broken, spoiled) make none.

### 4.5 Numbers
1. `<location code>-<device code>-<counter>`, six digits or more. The counter is per business on each phone and grows by one with each sale and return, whatever the location.
2. The number is taken in the same local transaction that saves the sale, so a crash can't use one twice.
3. If the app's data is cleared, the counter continues from the highest number the server knows for this phone's code (`GET /access`).
4. The number is for people; the ID is what the system uses. If a number still arrives twice, the second sale is recorded and marked, never refused.
5. A location's code can't be changed once a sale or return used it.

### 4.6 Returns
1. A return refers to one sale and to its lines. It gives back, for each line, the amount actually paid for that quantity after discount, with its tax. Each part is rounded half-up and never more than what is left of the line; the last part gives back exactly what is left, so rounding never leaves a santim. A phone that hadn't heard of another phone's return may round its part a santim differently; the server allows half a santim for each earlier return of that line.
2. The returns of a line can't add up to more than was sold. The phone checks what it knows; if two phones returned the same goods offline, the second return is quarantined (`return_exceeds_sale`) instead of refused, because the money may already have been given back.
3. A return can be made on any phone that has the sale. A sale made on another phone has to be opened online first.

### 4.7 Order and quarantine
1. A return waits for its sale to be sent (`references`).
2. If the sale is quarantined, its returns are too (`sale_quarantined`), and they're reviewed together.
3. **Accept** applies the command as if the permission had been there, with the original person, phone and time, and records who accepted it. **Dismiss** needs a reason and changes nothing except the review itself. Either can be done once.
4. Accepting a sale also records the returns that waited only for it. One that gives back more than was sold keeps waiting for its own decision (`return_exceeds_sale`), and the owner can still accept it, because the money is already gone. Dismissing a sale dismisses all its waiting returns: they have nothing to refer to.
5. A command that can't be recorded (its amounts are wrong, or the product got opening stock meanwhile) stays in the list with the reason, and can be dismissed.

## 5. Permissions

One new permission, `sales.return`.

| Permission | Owner | Manager | Cashier | Storekeeper |
|---|:-:|:-:|:-:|:-:|
| `sales.create`: sell; see one's own sales | ● | ● | ● | |
| `sales.discount`: change a price, give a discount | ● | ● | | |
| `sales.return` (new): returns | ● | ● | | |
| `reports.location`: see everyone's sales at the location | ● | ● | | |
| `business.owner`: review quarantined commands | ● | | | |

All are per location. An owner can give any of the first four to one person (slice 1 §4.7): `sales.discount` to a trusted cashier who bargains, for example.

## 6. Data model (PostgreSQL)

Tenant tables with `business_id` and an RLS policy in the same migration (ADR 0003). The app can insert and read, not update or delete.

- `sales(id, business_id, location_id, number, counter, number_repeated bool, price_level_id, discount_santim, discount_reason null, tax_name null, tax_included bool, tax_santim, total_santim, note null, actor_user_id, device_id, occurred_at, created_at)`. Indexed on `(location_id, occurred_at)` and `(business_id, number)`.
- `sale_lines(id, sale_id, business_id, position, product_id, product_name, product_unit_id, unit_key null, unit_name null, factor_milli, quantity_milli, list_price_santim null, server_price_santim null, price_santim, price_reason null, amount_santim, discount_santim, tax_rate_bp, tax_santim, total_santim)`
- `sale_returns(id, business_id, sale_id, location_id, number, counter, number_repeated bool, reason, tax_santim, total_santim, actor_user_id, device_id, occurred_at, created_at)`
- `sale_return_lines(id, return_id, business_id, sale_line_id, quantity_milli, restock bool, tax_santim, total_santim)`
- `payments(id, business_id, location_id, sale_id null, return_id null, method, amount_santim, tendered_santim null, reference null, actor_user_id, device_id, occurred_at, created_at)`. The amount is positive for money in, negative for money given back. Exactly one of `sale_id` and `return_id`; slice 6 adds debt payments.
- `stock_movements` gains the kinds `sale` and `return`, with `sale_line_id null` and `return_line_id null`, and checks that each kind has its own.
- `quarantined_commands`: `reviewed_at`, `reviewed_by` and `decision` exist already; gains `review_note null`.

## 7. API

Under `/businesses/:bid`. Writes go through `SyncWrite` as commands.

| Endpoint | Notes |
|---|---|
| `POST /sales` | A completed sale with its lines and payments. Answers the sale, its movements and the balances with their versions (slice 4 §8). `202` quarantined; `422 sale_math` (naming the first wrong amount), `payments_mismatch`, `product_not_found`, `unit_not_found`, `unit_factor`, `location_not_found`, `price_level_not_found`, and slice 4's quantity errors. |
| `POST /sale-returns` | A return. `202` also for `return_exceeds_sale` and `sale_quarantined`; `422 sale_not_found`, `sale_line_not_found`, `location_mismatch`, `sale_math`, `payments_mismatch`. Made at the sale's location. |
| `GET /sales?locationId&from&to&number&before` | 50 at a time, newest first. One's own sales, or everyone's with `reports.location`. |
| `GET /sales/:id` | A sale with its lines, payments and returns. |
| `GET /quarantine` | What waits for review, oldest first, up to 100, and how many in all. Each has the command as it was sent, who made it, on which phone, when, and why it was held. Owners. |
| `POST /quarantine/:id/review` | `{ decision: 'accept' \| 'dismiss', note }`. Online only. Answers which returns were reviewed with their sale. `422 already_reviewed`, or what the command's own endpoint refuses. |
| `GET /access` | Existing; gains `lastNumber`: the highest counter this phone has used, held-back commands included. |
| `PATCH /locations/:id` | Existing; gains `422 location_code_used` for a new code once a sale used the old one (§4.5). |

## 8. Mobile

- **Drift:** `carts` and `cart_lines`; `local_sales`, `local_sale_lines`, `local_payments`, `local_returns`; the counter. Saving a sale writes the sale, its stock movements, the counter and the outbox operation in one transaction.
- **Stock** uses slice 4's rule: the sale's movements count at once, and are dropped when the pulled balance includes them.
- **Kept on the phone:** its own sales of the last 30 days, and every sale not sent yet. Older ones and other phones' are read online (D-023).
- **Speed** on a phone with 2 GB: adding a product shows in the cart within 100 ms; **Complete** to receipt within 500 ms; the product list as fast as slice 3's with 5,000 products.
- **Large targets:** products and quantity buttons at least 48 dp; the total and the change in the largest type on the screen.
- **Strings** in en, am and om; the receipt too.

## 9. Error states

| Situation | What the person sees |
|---|---|
| No location where they may sell | "You can't sell at any location. Ask the owner." |
| Product without a price | "Enter a price" with the unit, before it's added |
| Price changed while the cart was open | "The price of X is now 95.00 (was 90.00)" on the line, with **Keep** for people with `sales.discount` |
| Payments don't cover the total | The amount still due, next to a disabled **Complete** |
| Offline | Nothing different: the sale is complete. The sync badge counts it. |
| Return of a sale this phone doesn't have, offline | "Connect to find this sale." |
| Returning more than is left | "Only 2 bottles of this line can still be returned." |

## 10. Acceptance criteria

1. A cashier sells one item for cash, offline, in under 10 seconds from Home. The stock is lower at once, and the sale reaches the server once when the connection returns.
2. A cart of 10 lines in different units, with a discount, tax and two payment methods has the same total to the santim on the phone and on the server. `cases.json` includes tax included and added, exempt lines, fractions of a unit, and discounts that don't divide evenly.
3. A sale made offline is recorded as made after the price changed, the carton's factor changed, the product was archived, and the location stopped selling.
4. A connection lost after sending, or the app killed during **Complete**, gives one sale or none, never two and never half of one.
5. Two phones selling at the same shop offline give different numbers, and the balance after sync is right.
6. After the app's data is cleared, the next number continues from the last one the server knows.
7. A cashier without `sales.discount` can't change a set price or give a discount; if the permission was removed while offline, the sale is quarantined whole, and stock and payments don't change.
8. The owner accepts a quarantined sale: it's recorded with the cashier, phone and time it was made. A dismissed one changes nothing and stays in the log.
9. A sale returned in three parts gives back exactly what was paid. Two phones that return the same goods offline: the second is quarantined.
10. A cashier sees only their own sales; a manager sees the shop's; neither sees another shop's.
11. The cart survives the lock screen, closing the app, and switching to another person and back.
12. The ledger's balances still equal the sum of the movements after the e2e run (slice 4, criterion 7).
13. The receipt shares as an image and as text, in am, om and en.
14. The speeds in §8, on a phone with 2 GB.

## 11. Decisions (2026-12-24)

The proposals below stand (D-039), unless the product owner changes them. The first three change what gets built, so they matter most. Item 7 still needs an accountant before the pilot.

1. **Reviewing held-back sales.** The roadmap has this in slice 10. *Proposal: build it here.* Until now a held-back command was a stock correction; from this slice it's a sale the customer already paid for, and without review it would be missing from stock and cash for months.
2. **Bargaining.** *Proposal: a cashier can't change a set price unless the owner gives them `sales.discount`.* If cashiers in Merkato usually bargain, the Cashier template should include it instead.
3. **Returns.** *Proposal: a new permission, `sales.return`, for Owner and Manager.* A cashier who makes a mistake calls the manager.
4. **Selling something that isn't in the catalog.** *Proposal: not possible; the product is added first (it takes a name and a unit).* A free "other item" line is quicker, but its stock is never counted.
5. **Payment methods.** *Proposal: cash, telebirr, CBE Birr, bank transfer, other, the same for every business, with an optional reference.*
6. **Rounding cash to whole Birr.** *Proposal: none.* The customer pays the exact total; a discount covers "forget the 50 cents".
7. **Tax receipts.** The shared receipt is a record for the customer. *Proposal: it says that it isn't a fiscal receipt.* Whether a registered business may use it, and the wording, need checking with an accountant before the pilot.
8. **Interviews.** The roadmap says merchant interviews and prototype testing come before this screen is final. *Proposal: build the server and the sale rules first, and test the Sell screen with two or three merchants before finishing it.*
