# Slice 6 — Customers and credit

- **Status:** Ready to build. As with slice 5, the product owner left the decisions to the builder (2026-12-24), so the proposals in §11 stand; any of them can still change.
- **Date:** 2026-12-24
- **Decisions used:** D-016 and D-028 (ADR 0001), D-018, D-021, D-022, D-023, D-024 (ADR 0002), D-031, D-039, D-040 (§11)
- **Depends on:** slice 5 (sales, returns, payments, review of held commands). **Followed by:** slice 7, whose supplier ledger works the same way in the other direction.

## 1. Goal

A merchant can let a customer pay later and always know who owes what, and why. Every Birr of a customer's debt can be traced to a sale, a payment, a return or a correction, with who recorded it and when. It works without a connection, like everything else at the counter.

The debt is never a number someone types over. It's the sum of its entries, as stock is the sum of its movements (slice 4).

## 2. Scope

**In:**
- customers: a name, and optionally a phone number, a note and a credit limit
- choosing a customer on a sale; walk-in sales stay possible without one
- leaving all or part of a sale unpaid, for a chosen customer
- collecting debt ("Money received"), with one or more payment methods, a number and a receipt
- returns that take the amount off what the customer owes
- what a customer already owed before Vexon, and corrections with a reason, including a debt that won't be paid
- cancelling a payment recorded by mistake
- a customer's page: what they owe, their history, and a statement to share
- the owner's review of these commands when they are held back

**Out:**
- due dates, reminders and interest (§11, item 6)
- payments matched to particular sales: a payment lowers what the customer owes in total
- merging two records of the same customer
- special prices for one customer (the price level is chosen on the sale, slice 5)
- suppliers (slice 7), the daily cash summary (slice 8), and reports of debt by location or age (slice 9)
- calling or messaging a customer from the app

## 3. User flows

### 3.1 Selling to a customer
1. On the Pay screen, **Customer** is "Walk-in" unless one is chosen. Tapping it opens the customers: search by name or phone, with **Add customer** at the top.
2. Once chosen, the row shows the name and what they owe now.
3. Payments work as before. If they don't cover the total, a person who may give credit sees the rest as **On credit**, and the button reads **Complete, 700.00 on credit**. Nothing has to be typed for a sale that's entirely on credit: with no payment, the whole total is on credit.
4. Without a customer, or without the permission, **Complete** stays disabled until the payments cover the total, and the screen says why.
5. The receipt shows the customer, what was paid, and what was left on credit.

### 3.2 Adding a customer
**Add customer** asks for a name; the phone number is optional. If this phone knows a customer with the same number or the same name, it says so and offers that one. It's only a warning: two people can share a name, or a phone.

### 3.3 Collecting debt
1. Home → **Customers**: those who owe, largest first, each with when they last paid, and the total owed at the top; **All** shows the rest. Search as above.
2. A customer's page: what they owe, **Money received**, and their history.
3. **Money received** starts with the full debt; the person changes it to what they were given. Methods and change work as on the Pay screen.
4. The receipt shows the amount, the method, and what is still owed, and can be shared.
5. More than the debt this phone knows is allowed, after a warning: "Abebe owes 500.00. The other 200.00 will be kept as paid ahead." Another phone may know of a sale this one hasn't heard of, and the money has been handed over either way.

### 3.4 Returning goods bought on credit
The return screen (slice 5) gains **Take off what they owe**, when the sale has a customer. It starts with the return's amount, or the whole debt if that's less; the rest is money to give back. The person can change it.

### 3.5 Old debts, corrections, mistakes
With `customers.manage`, a customer's page has a menu:
- **They already owed** (once per customer): what was in the notebook before Vexon.
- **Correct the debt**: more or less, with a reason: *won't be paid*, *mistake* or *other*. A note is required for *other*.
- **Edit**: name, phone, note, credit limit; **Archive**.
- On a payment in the history: **Cancel this payment**, with a reason. It needs a connection.

### 3.6 Statement
**Share statement** on the customer's page: the business and customer names, a period (this month, last month, all), what was owed at its start, each entry with its date, number, amount and the balance after it, and what is owed at its end. Shared as text or an image, in the language and calendar of the phone. It needs a connection, because other phones' entries are on the server.

### 3.7 Two people changed the same customer
Changes to different details (one the phone number, one the note) are both kept, without asking. If both changed the same detail, the sync screen shows both versions and asks which to keep. Sales and payments of that customer don't wait for the answer.

## 4. Business rules

### 4.1 Customers
1. A customer belongs to the business, not to a location: they may buy at one shop and pay at another. Their debt is one amount for the whole business. Each entry still records its location, for the reports of slice 9.
2. Names needn't be unique. The phone number is stored in its international form when it can be read as an Ethiopian one, else as it was typed.
3. Archiving hides a customer from the lists. One who owes, or has paid ahead, still shows under those who owe. A sale or payment made meanwhile for an archived customer is recorded.
4. **Adding a customer is never refused for a missing permission.** A sale waits for its customer to be sent first, and a refused customer would take the sale down with it (ADR 0001). The app only offers it to people who may see customers; the server records who added it.

### 4.2 The ledger
1. Every change to a debt is an entry: append-only, with a signed amount in santim. Positive means the customer owes more.

| Kind | Amount | Made by |
|---|---|---|
| `opening` | + | what they owed before Vexon; once per customer |
| `sale` | + the part left on credit, 0 if paid in full | every sale with a customer |
| `return` | − the part taken off the debt, 0 if all given back in money | every return of such a sale |
| `payment` | − | money received |
| `payment_cancelled` | + | cancelling one, for exactly its amount, once |
| `correction` | ± | a correction, with its reason |

2. Sales and returns paid in full make an entry of 0, so the history shows everything the customer bought.
3. The balance is the sum of the entries. The server keeps it with each entry and raises its version by one, as with stock (slice 4 §4), and stores on the entry the balance and version it produced.
4. A balance can be below zero: the customer has **paid ahead**. It's shown in those words, never as a minus sign, and the next credit uses it up.
5. Two phones can collect the same debt offline. Both payments are recorded, because both were made, and the customer has paid ahead by the second.

### 4.3 Credit on a sale
1. A sale carries its customer and `creditSantim`. Payments + credit = total, exactly. Credit needs a customer.
2. The sale stores the customer's name as it was (ADR 0001 §8).
3. Credit needs `sales.credit` at the sale's location. A sale with credit from someone without it is held back whole, like one with a discount (slice 5 §4.3). Naming a customer on a paid sale needs nothing more than `sales.create`.
4. **Credit limit:** optional, per customer; 0 means no credit. If the debt this phone knows plus the new credit is above it, only a person with `customers.manage` can complete the sale, after a warning. The server never refuses or holds back a sale for its limit, because the goods are gone; it notes in the audit log that the limit was passed.

### 4.4 Money received
1. A payment is one command: its amount, one to ten payment methods that add up to it, the customer and the location. It takes a number from the same counter as sales and returns (slice 5 §4.5).
2. It lowers the debt as a whole. It isn't attached to a sale.
3. It needs `payments.customer_collect` at the location.
4. **Cancelling** gives back each method's amount and restores the debt. It's done online, so the same payment can't be cancelled twice, and a payment not sent yet has to be sent first.

### 4.5 Returns
1. A return carries `creditSantim`, the part taken off the debt. Money given back + credit = the return's total. Credit needs the sale to have a customer.
2. The server doesn't compare the credit with the debt: the phone may not have known it exactly, and the difference is only money paid ahead.

### 4.6 Order and review
1. A sale, payment, entry or edit waits for its customer to be sent (`references`).
2. Payments and entries from someone who lost the permission are held for the owner (slice 5 §4.7) and accepted or dismissed one by one. A payment isn't held because the sale before it was: the money was received whatever the owner decides about the sale. If that sale is dismissed, the customer has paid ahead, and the owner sees it.
3. In the transaction, locks are taken in one order: sale, number, stock in product order, then the customer. Two commands never wait for each other in a circle.

## 5. Permissions

Two new permissions, `sales.credit` and `customers.manage`.

| Permission | Owner | Manager | Cashier | Storekeeper |
|---|:-:|:-:|:-:|:-:|
| `sales.credit` (new): leave a sale unpaid | ● | ● | | |
| `payments.customer_collect`: record money received | ● | ● | ● | |
| `customers.manage` (new): edit, archive, limits, old debts, corrections, cancelling payments, going over a limit | ● | ● | | |

- **Seeing customers**, their numbers and what they owe needs any of the three, at any location. A phone where nobody signed in has one never receives them, and one that loses the last one deletes them.
- Credit, payments, old debts and corrections are checked at their location. Editing needs `customers.manage` at any location, as products do.
- An owner can give or take any of them for one person (slice 1 §4.7): `sales.credit` to a trusted cashier, for example.

## 6. Data model (PostgreSQL)

Tenant tables with `business_id` and an RLS policy in the same migration (ADR 0003).

- `customers(id, business_id, name, phone null, note null, credit_limit_santim null, archived_at null, version, created_by, created_at, updated_at)`. Select, insert, update.
- `customer_payments(id, business_id, customer_id, location_id, number, counter, number_repeated bool, total_santim, note null, actor_user_id, device_id, occurred_at, created_at)`. Select and insert only.
- `customer_entries(id, business_id, customer_id, location_id, kind, reason null, amount_santim, sale_id null, return_id null, payment_id null, note null, balance_santim, balance_version, actor_user_id, device_id, occurred_at, created_at)`. Select and insert only. Unique `(customer_id, balance_version)`; one `opening` per customer; one `payment_cancelled` per payment. Checks that each kind has its own reference and sign. A sale's, return's or payment's entry has its ID, so a phone finds its own entry without being told.
- `customer_balances(customer_id, business_id, balance_santim, version, last_paid_at null, updated_at)`. Select, insert, update. `last_paid_at` is when the latest payment that still stands was made.
- `sales` gains `customer_id null`, `customer_name null` and `credit_santim` (default 0); `sale_returns` gains `credit_santim` (default 0).
- `payments` gains `customer_payment_id null`. Exactly one of `sale_id`, `return_id` and `customer_payment_id`. For a customer payment the amount is positive, or negative for its cancellation.

## 7. API

Under `/businesses/:bid`. Writes go through `SyncWrite`.

| Endpoint | Notes |
|---|---|
| `POST /customers` | `{ id, name, phone, note }`. Any member, also one deactivated while offline (§4.1). A credit limit is set by editing, which needs `customers.manage`. |
| `PATCH /customers/:id` | Only the changed details. `If-Match`; `412` with the current state. `customers.manage`. |
| `POST /customer-payments` | Money received. `201` with the payment, its entry and the balance; `202` held back; `422 customer_not_found`, `location_not_found`, `payments_mismatch`. |
| `POST /customer-payments/:id/cancel` | `{ reason }`. Online, so it's recorded at the server's time. `customers.manage` at the payment's location; `422 already_cancelled`. |
| `POST /customer-entries` | An old debt or a correction. `202` held back; `422 customer_not_found`, `opening_exists`. |
| `GET /customers/:id/entries?from&to&before` | History, newest first by when each was made, 50 at a time, with its number, its total and what was owed after it. A sale made offline can arrive after later ones, so that amount is added up in this order, not the order of arrival. With `from`, also what was owed just before it. |
| `POST /sales`, `POST /sale-returns` | Gain the fields of §6. Answers gain `customer`: the entry and the balance, or null. `422 customer_not_found`, `credit_without_customer`. |
| `GET /sync/customers/changes`, `GET /sync/customer-balances/changes` | Pulled by phones that may see customers (§5); empty for the others. |
| `GET /quarantine`, `POST /quarantine/:id/review` | Also payments and entries. |
| `GET /access` | `lastNumber` counts payments too. |

`creditSantim` and `customerId` may be left out and then mean 0 and none, so a phone with the previous version keeps working.

## 8. Mobile

- **Drift schema 8:** `cached_customers`, `cached_customer_balances`, `local_customer_payments`, `local_customer_entries`; `local_sales` gains the customer, their name and the credit, `local_returns` the credit, and `carts` the customer.
- **What a customer owes** is the pulled balance plus this phone's entries that it doesn't include yet, by the version rule of slice 4 §8. Saving a sale, payment or return writes its entry in the same transaction.
- **Customer edits** keep the values they replaced next to the change, so a conflict can be settled detail by detail (§3.7).
- **Offline:** everything except the history, the statement and cancelling a payment. The customer's page then shows the debt, how fresh it is, and this phone's own entries not sent yet.
- **Speed** on a phone with 2 GB, with 2,000 customers: search shows results within 100 ms, and **Complete** stays within slice 5's 500 ms.
- **Strings** in en, am and om; receipts and statements too. The words are "owes", "paid ahead" and "money received", never "debit", "credit balance" or "receivable".

## 9. Error states

| Situation | What the person sees |
|---|---|
| Payments don't cover the total, no customer | "Choose a customer to leave 700.00 unpaid." |
| Payments don't cover the total, no permission | "700.00 is still to be paid. You can't sell on credit." |
| Above the credit limit, no `customers.manage` | "Abebe may owe up to 5,000.00 and owes 4,800.00. Ask a manager." |
| Above the credit limit, with it | The same amounts, with **Sell anyway** |
| More received than owed | §3.3, item 5 |
| History or statement, offline | "Connect to see the history." with this phone's unsent entries |
| Cancelling a payment, offline or not sent yet | "Connect to cancel this payment." |
| Same customer added on two phones | Both stay. The balance of one can be moved to the other by two corrections. |

## 10. Acceptance criteria

1. Offline, a manager sells to a new customer, part in cash and the rest on credit. The customer owes the rest at once on that phone, and the customer and the sale both reach the server once, in that order.
2. A cashier without `sales.credit` can't leave a sale unpaid. If the permission was removed while offline, the sale is held back whole, and the debt, stock and payments don't change until the owner accepts it.
3. A person who lost every permission, or was deactivated, while offline still has the customer they added recorded, and the sale that needed it is held back rather than lost.
4. Two phones collect the same debt offline: both payments are recorded, and the customer has paid ahead by the second.
5. A sale on credit is returned in three parts: the debt goes down by exactly what the parts were worth, and no money is given back until the debt is gone.
6. Whatever the order in which sales, payments, returns, corrections and cancellations arrive, the balance equals the sum of the entries, and each entry's balance is the one before it plus its amount.
7. Cancelling a payment restores the debt and the money by method; a second cancellation is refused.
8. Two people change different details of a customer offline: both changes are kept. The same detail: the second person is asked, and sales to that customer aren't held up.
9. A storekeeper's phone never receives a customer's name, number or debt; a cashier's phone deletes them when the cashier loses the permissions.
10. No business can read or write another's customers, entries, payments or balances.
11. A connection lost after sending, or the app killed while saving, gives one payment or none.
12. The statement's opening amount plus its entries equals its closing amount, in am, om and en, and in both calendars.
13. A phone with the previous version still sells and returns.
14. The speeds in §8, on a phone with 2 GB.

## 11. Decisions (2026-12-24)

The proposals below stand (D-040), unless the product owner changes them.

1. **Who may give credit.** *Proposal: Owner and Manager, through `sales.credit`; the owner can add a cashier.* Credit is money leaving the shop, so it starts closed.
2. **Walk-in sales** (product spec §10, question 10). *Proposal: a customer is optional, and required only when something is left unpaid.*
3. **One debt per customer** for the whole business, not one per shop. *Proposal: yes.* A merchant asks "how much does Abebe owe me", not "owe this branch".
4. **What a payment pays.** *Proposal: the total debt, not a chosen sale.* It's how a notebook works, and it can't go wrong when phones are offline.
5. **Credit limit.** *Proposal: optional, checked on the phone; a manager can go over it.*
6. **Due dates and reminders.** *Proposal: not in the pilot.* The list shows who owes most and when they last paid. To ask merchants about.
7. **Bad debts.** *Proposal: a correction with the reason "won't be paid", kept apart from mistakes, so slice 9 can show it as a loss.*
8. **Who sees customers.** *Proposal: people who sell on credit, collect debt or manage customers, which includes cashiers and excludes storekeepers.*
