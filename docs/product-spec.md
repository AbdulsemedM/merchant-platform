# Ethiopian Merchant Management Platform

## Product Requirements & Technical Planning Document

**Document version:** 0.5.6
**Status:** Discovery / pre-MVP specification — slice 0 (foundation) in progress
**Prepared for:** Product owner and Claude AI development assistant
**Primary market:** Ethiopia
**Initial languages:** Amharic, Afaan Oromoo, English
**Product category:** Inventory, sales, purchasing, and lightweight business management for wholesalers and retailers

### Change log

| Version | Change |
|---|---|
| 0.4 | Initial discovery specification. |
| 0.5 | Confirmed: real product heading to merchant pilot; NestJS + PostgreSQL backend (D-014); offline-first from day one (D-016); Ethiopian + Gregorian calendar (D-017); users may belong to multiple businesses (D-020); negative stock allowed and flagged (D-021); customer credit in MVP (D-022); Android-only pilot on low-end devices (D-023). Added §16 delivery roadmap and §17 architecture summary. Answered §10 questions 1, 8, 12, 33, 37, 38. |
| 0.5.1 | Client sync engine is synclane 1.0 (D-028); ADR 0001 maps the sync model onto it. |
| 0.5.2 | Identity is a verified email; users sign in with email or phone number, and the code always goes by email, with no SMS (D-026, ADR 0004 revised). Locations: shops and warehouses with a can-sell switch, added by the owner (D-029). Registration fields (D-030). Role templates with per-person changes (D-031). Answered §10 questions 2–5 and 23–25. Slice 1 spec drafted in `docs/slices/01-identity-tenancy.md`. |
| 0.5.3 | Catalog (slice 3): `products.manage` permission (D-032), prices by location as a business option (D-033), optional sales tax (D-034), pilot catalog limits (D-035). Cost price comes with stock receiving; products are typed on the phone, no import. Spec in `docs/slices/03-catalog.md`. |
| 0.5.4 | Passwords (D-036): sign in with email or phone and a password; email codes only to create an account (owners and invited employees) and for a forgotten password; phone required; PIN per phone unchanged. Gmail sends email in the pilot (D-037). D-026 and ADR 0004 revised. Spec in `docs/slices/01b-passwords.md`. Brand: the app is called Vexon. |
| 0.5.5 | Inventory ledger (slice 4), proposed: stock is a ledger of movements per location in thousandths of the base unit; opening stock, adjustments with reasons (damaged, expired, lost tracked separately) and counts recorded as differences; no count approval, batches or expiry in the pilot; one low-stock level per product (D-038, proposed). Answers §10 questions 13–17 as proposals. Spec in `docs/slices/04-inventory.md`. |
| 0.5.6 | Sales (slice 5, D-039) and customers with credit (slice 6, D-040), going ahead unless changed: customers optional on a sale and required for credit; one debt per customer for the whole business, kept as a ledger; new permissions `sales.credit` and `customers.manage`. Answers §10 question 10 as a proposal. Specs in `docs/slices/05-sales.md` and `docs/slices/06-customers-credit.md`. |

------------------------------------------------------------------------

## 1. Product vision

Build an easy-to-use merchant management application for Ethiopian businesses, especially:

1. Merkato wholesalers.
2. Mini-markets.
3. Small grocery shops (Gebeya).

The product should help merchants manage stock, record sales and purchases, track money, manage employees, and oversee multiple shops or warehouses without requiring accounting knowledge or advanced digital literacy.

This should not be a complicated ERP system with translated labels. The product experience must be designed around the daily work of local merchants. A first-time user with limited literacy or smartphone experience should be able to learn the most important tasks quickly.

### Product promise

**Know what you have, know what you sell, and know where your money goes.**

### Product principles

- **Simple first:** prioritize common actions and hide advanced complexity until needed.
- **Visual and guided:** use recognizable icons, product photos, large touch targets, clear numbers, and short instructions.
- **Local by design:** support Amharic and Afaan Oromoo as first-class languages, as well as English.
- **Works with unreliable internet:** offline-first; the app works fully for daily tasks without a connection and synchronizes safely (D-016).
- **Accurate stock:** every stock change must be traceable to a transaction or adjustment.
- **Branch separation:** each shop or warehouse has its own operational records.
- **Owner visibility:** business owners can see consolidated information across locations.
- **Permission-aware:** employees should only see and perform actions they are authorized to perform.
- **Expandable:** start with a focused MVP, but avoid data structures that block future capabilities.

------------------------------------------------------------------------

## 2. Target customers and business profiles

The platform should support three initial merchant profiles using a shared product foundation. These are operating modes/configurations, not three separate applications.

### 2.1 Merkato wholesalers

Typical needs:

- Purchase products in bulk.
- Sell in bulk and, where applicable, sell individual units.
- Maintain wholesale and retail prices.
- Manage suppliers and supplier balances.
- Manage customer debts and credit sales.
- Track cartons, boxes, packs, pieces, kilograms, liters, and other units.
- Manage one or more shops and warehouses.
- Transfer stock between locations.
- Track large purchase and sales transactions.
- Review stock valuation, sales, outstanding debts, and estimated profit.

### 2.2 Mini-markets

Typical needs:

- Fast point-of-sale workflow.
- Product catalog and barcode scanning.
- Multiple employees and cashier permissions.
- Stock receiving and purchasing.
- Expiry-date tracking for applicable products.
- Returns, discounts, and payment recording.
- Daily cash reconciliation.
- Low-stock alerts.
- Branch-level and consolidated reports.

### 2.3 Small grocery shops (Gebeya)

Typical needs:

- Very simple product and stock management.
- Quick sales recording.
- Basic purchase and stock receiving.
- Simple income and expense recording.
- Customer credit/debt tracking.
- Low-stock warnings.
- Easy daily sales and cash summary.
- Minimal navigation and limited setup requirements.

### 2.4 Shared platform, configurable experience

All business profiles should use shared underlying concepts for products, units, stock movements, sales, purchases, branches, employees, and financial records.

The selected business profile may configure:

- Default home dashboard.
- Main navigation emphasis.
- Setup guidance.
- Optional feature visibility.
- Common sales workflow.
- Suggested units and product fields.

Do not create separate incompatible databases or application codebases for each merchant profile.

------------------------------------------------------------------------

## 3. Confirmed product decisions

The following decisions have been explicitly made and should be treated as confirmed requirements.

| Area | Confirmed decision |
|---|---|
| Target market | Merkato wholesalers, mini-markets, and small grocery shops |
| Business model | One platform supporting all three merchant profiles |
| Sales channels | A business can support both wholesale and retail sales |
| Product units | A product can have multiple selling/purchasing units |
| Unit conversion | Configurable conversions, e.g. 1 carton = 12 pieces |
| Pricing | Multiple price levels, such as wholesale, retail, and special customer prices |
| Multi-location | One business account can contain multiple shops/branches and warehouses |
| Branch operations | Each branch/location has separate stock, sales, purchases, employees, cash records, and operational history |
| Central oversight | Owner can see consolidated information across locations |
| Stock transfer | Stock can be transferred between locations with a traceable transfer workflow |
| Employee assignment | An employee can be assigned to multiple branches |
| Permissions | Employee access should be role- and branch-aware |
| Accounts (v0.5) | A user can own or belong to multiple separate businesses and switch between them |
| Offline (v0.5) | Offline-first from the first release |
| Negative stock (v0.5) | Allowed and flagged; a real sale is never blocked because displayed stock is zero |
| Credit (v0.5) | Customer credit sales and debt collection are in the MVP |
| Calendar (v0.5) | Ethiopian and Gregorian calendars, user-selectable |
| Platform (v0.5) | Android only for the pilot, optimized for low-end devices |

### 3.1 Important interpretation

A business may sell wholesale and retail at the same time. Do not make the business type a restriction that prevents either sale type.

A branch's stock must be independent from other branches. A transfer should move stock through an explicit dispatch/receipt process rather than simply changing two quantities without an audit trail.

An employee may have different permissions at different branches. For example, the same person could be a cashier at Branch A and a manager at Branch B.

A user may own one business and be an employee of another. Memberships are per business; data never crosses business boundaries.

------------------------------------------------------------------------

## 4. Languages and low-literacy user experience

### 4.1 Initial languages

- Amharic (አማርኛ)
- Afaan Oromoo
- English

Language must be selectable during onboarding and changeable later in settings.

### 4.2 Localization requirements

Plan for:

- Translation of all interface labels, errors, confirmations, empty states, and notifications.
- Correct rendering of Ethiopic and Latin scripts.
- Fonts that support Amharic and Afaan Oromoo characters.
- Local terminology reviewed with actual merchants.
- Localized date, number, and currency presentation.
- Ethiopian and Gregorian calendar display (D-017). Dates are stored in UTC; the Ethiopian calendar is the default display for Amharic and Afaan Oromoo users.
- Product names that merchants may enter in any language.
- Language preference per user, not necessarily only per business.
- Layout flexibility for translated text of different lengths.

Do not hardcode user-facing strings in widgets or business logic. Use a localization system with translation resource files.

Technical note: Flutter's built-in Material/Cupertino localizations do not include Afaan Oromoo (`om`). The app provides its own Oromo strings and falls back to English for built-in widget strings (date pickers, etc.) until custom delegates are written.

### 4.3 Low-literacy UX requirements

- Use large, clear buttons for primary actions.
- Prefer a small number of top-level navigation items.
- Pair icons with short labels; do not rely on unfamiliar icons alone.
- Use product images and visual categories where useful.
- Display prices and quantities prominently.
- Use simple language and short instructions.
- Confirm important or irreversible actions in plain language.
- Provide clear success/error feedback.
- Avoid dense tables on small mobile screens.
- Use guided flows for first-time setup and complex tasks.
- Make the most common tasks reachable in very few steps.
- Avoid requiring users to understand accounting terminology.
- Provide helpful empty states and examples.
- Test with merchants who have limited experience using business applications.

### 4.4 Possible future accessibility features

These are ideas for later research, not confirmed MVP requirements:

- Amharic and Afaan Oromoo voice-assisted actions.
- Read-aloud summaries.
- Voice search for products.
- Guided audio onboarding.
- Camera-based product/barcode lookup.

Voice commands must not silently perform financial or stock-changing actions. The application should show or read back the intended action and require confirmation.

------------------------------------------------------------------------

## 5. Proposed application modules

The following is the proposed module map. MVP scope is defined in §9 and sequenced in §16.

### 5.1 Dashboard

Potential dashboard information:

- Today's sales.
- Payments received.
- Expenses recorded.
- Estimated cash position.
- Products running low.
- Recent transactions.
- Outstanding customer balances.
- Outstanding supplier balances.

Dashboard content should depend on role and selected branch. An owner may see consolidated business figures and compare branches. A cashier should see only relevant operational information.

Avoid overwhelming a small grocery merchant with too many metrics.

### 5.2 Product and inventory management

Potential capabilities:

- Create, edit, archive, and search products.
- Product name and optional image.
- SKU/internal product code.
- Barcode, when available.
- Category and optional brand.
- Base stock unit.
- Additional purchase and selling units.
- Unit conversion definitions.
- Cost information.
- Multiple selling price levels.
- Reorder/low-stock threshold.
- Product-specific stock by branch.
- Stock count and adjustment.
- Stock movement history.
- Optional batch and expiry tracking.
- Product returns and damaged/expired stock handling.

#### Product units and conversions

A product should have a consistent base unit for inventory calculations.

Example:

- Product: Cooking oil 1L.
- Base unit: bottle.
- Additional unit: carton.
- Conversion: 1 carton = 12 bottles.

If the branch has 120 bottles and sells 2 cartons, stock becomes 96 bottles.

The system must avoid floating-point rounding errors for quantities and money. **Decision (ADR 0002):** money is stored as integer santim; quantities as integer thousandths of the base unit; conversion factors as integers relative to the base unit.

Conversions should be explicit and auditable. Changing a conversion after transactions exist must not rewrite historical quantities or transaction records. **Decision:** conversions are versioned; every transaction line snapshots the factor it used.

#### Stock movement ledger

Do not treat current quantity as the only source of truth.

Every stock change should have a movement record, such as:

- Purchase received.
- Sale completed.
- Customer return accepted.
- Supplier return dispatched.
- Branch transfer dispatched.
- Branch transfer received.
- Manual adjustment.
- Damaged/expired stock write-off.
- Opening stock entry.

Current stock should be derived or maintained consistently from these movements. Every movement should reference its source transaction where applicable.

**Negative stock (D-021):** because devices sell offline, two devices may sell the last units of a product before synchronizing. Stock is therefore allowed to go negative. Negative balances are flagged on the owner/manager dashboard and resolved through a stock count or adjustment.

### 5.3 Sales / point of sale

Potential capabilities:

- Create a sale.
- Search or scan a product.
- Select selling unit.
- Enter quantity.
- Apply appropriate price level.
- Apply authorized discounts.
- Select customer, optionally.
- Record one or more payment methods.
- Record partial payment and remaining debt, if credit is enabled.
- Complete sale and reduce stock.
- Print or share receipt, subject to supported hardware and local requirements.
- View, search, and return eligible sales.

A sale should be associated with a business, branch, user/cashier, and a unique transaction number. Because sales are created offline, transaction numbers combine branch code, device code and a per-device counter (e.g. `MK1-D03-000123`).

Payment methods for the pilot are recorded, not integrated: cash, telebirr, CBE Birr, bank transfer, other. Split payments are allowed.

#### Wholesale and retail pricing

The system should support multiple price levels, for example:

- Wholesale.
- Retail.
- Special customer or negotiated price.

The exact price list names and behavior remain configurable. A merchant may not need every price level.

At sale time, the application should make the selected price clear. Authorized users may be allowed to override a price, with a reason and audit record where appropriate.

Never silently change a previously completed transaction when a product's current price is updated.

### 5.4 Purchasing and suppliers

Potential capabilities:

- Supplier directory.
- Purchase order or simple purchase entry.
- Record supplier invoice/reference, if available.
- Receive stock into a specific branch or warehouse.
- Record purchase unit and quantity.
- Record unit cost and additional costs where needed.
- Record amount paid and outstanding supplier balance.
- Supplier returns.
- Purchase history and supplier statement.

The MVP begins with direct purchase receiving; purchase orders are a later enhancement.

### 5.5 Customers and customer credit

In the MVP (D-022).

- Customer directory, with minimal required fields.
- Customer contact information, optional.
- Customer transaction history.
- Credit sales and partial payments.
- Outstanding balance.
- Payment collection.
- Customer statement.
- Return/credit adjustment.
- Optional credit limit.

Customer credit must be represented as traceable transactions, not merely an editable balance.

### 5.6 Simple bookkeeping

The bookkeeping module should be understandable to a merchant without accounting training.

Potential capabilities:

- Record income not already represented by a sale.
- Record expenses.
- Categorize expenses.
- Record cash received and paid.
- Track customer money owed.
- Track supplier money owed.
- Record owner cash injection or withdrawal, if included in the agreed model.
- View daily cash summary.
- View transaction history.
- Show estimated sales, costs, expenses, and profit.

Important accounting distinction:

- Sales revenue is not the same as cash received.
- A credit sale creates a customer receivable; it does not mean the full amount was received in cash.
- A supplier purchase on credit creates a payable; it is not the same as a paid expense.
- Stock purchases are inventory acquisition and should not automatically be treated as an operating expense for profit reporting.
- Profit calculations require cost-of-goods-sold logic and reliable product cost data.

The MVP should use clear labels such as "Money received," "Money paid," "Customers owe," and "We owe suppliers." Avoid presenting a number as accounting-grade profit unless its calculation and assumptions are clear.

### 5.7 Branches and warehouses

A business account can contain multiple operational locations.

Each location should have its own:

- Inventory balance and movement history.
- Sales and returns.
- Purchases and receipts.
- Assigned employees.
- Cash records and reconciliation.
- Expenses.
- Operational reports.

The owner can view consolidated business information and drill down into a specific location.

A location may be classified as a shop/branch or warehouse. Confirm whether warehouses can also sell directly before finalizing requirements.

### 5.8 Stock transfers

Proposed transfer workflow:

1. An authorized user creates a transfer from a source location to a destination location.
2. The transfer contains products, units, quantities, and notes.
3. The source location dispatches the transfer.
4. Stock is no longer available at the source once dispatch is confirmed.
5. The destination receives and confirms actual quantities.
6. The system records received, missing, damaged, or rejected quantities as appropriate.
7. The transfer is closed or flagged for resolution.

Possible statuses:

- Draft.
- Pending approval (if approval is enabled).
- Dispatched / in transit.
- Partially received.
- Received.
- Rejected.
- Cancelled.

Do not add stock to the destination before receipt confirmation. Define treatment of in-transit stock so consolidated stock reports do not double-count it.

Transfer state changes are validated by the server (ADR 0001): a second dispatch or receipt of the same transfer from another device is rejected and shown to the user.

### 5.9 Employees, roles, and permissions

Initial proposed roles:

| Role | Example responsibilities |
|---|---|
| Business owner | Full business access and consolidated reports |
| General manager | Manage assigned locations and operations |
| Branch manager | Manage one or more assigned branches |
| Cashier | Sales and permitted payment operations |
| Storekeeper | Receive, count, and transfer stock |
| Accountant | Financial records and reports |

These are starting templates, not immutable roles. Consider custom permissions and role configuration after the basic permission model is defined.

Requirements:

- One employee can be assigned to multiple branches.
- Permissions can differ by branch.
- A user can have different roles in different branches.
- Business-wide access must be explicitly granted.
- A user should only access the businesses they belong to.
- Sensitive actions should be permission-controlled.
- Track who performed important actions.
- Provide a way to deactivate an employee without deleting transaction history.
- Consider PIN-based quick access for shared shop devices, while maintaining user attribution and secure session handling.

Potential sensitive permissions:

- Change selling price.
- Apply discounts.
- View cost price and profit.
- Record expenses.
- Receive supplier payments.
- Collect customer debt.
- Adjust stock.
- Approve transfers.
- View consolidated reports.
- Manage employees.
- Export business data.

### 5.10 Reports and analytics

Potential reports:

- Daily/weekly/monthly sales.
- Sales by branch.
- Sales by product.
- Sales by cashier.
- Purchase history.
- Current stock by branch.
- Low-stock products.
- Stock valuation.
- Stock movement history.
- Customer balances.
- Supplier balances.
- Expenses by category.
- Cash reconciliation.
- Estimated gross profit and operating result, with transparent assumptions.

### 5.11 Offline operation and synchronization

Offline-first is confirmed (D-016). The design is recorded in ADR 0001 (`docs/decisions/0001-offline-first-sync.md`). Summary:

- The local database (SQLite via Drift) is the source of truth for the UI.
- Records use client-generated UUIDv7 identifiers, which double as idempotency keys.
- Business transactions (sales, payments, receipts, adjustments, expenses) are append-only commands written to a durable local outbox in the same local transaction as the record.
- The server applies each command atomically and is idempotent on the command ID.
- Master data (products, prices, customers, suppliers) uses optimistic versioning; conflicts are surfaced to the user.
- Server-validated state machines govern multi-step workflows such as transfers.
- Devices pull changes through a per-business, monotonic change feed filtered by permissions.
- Commands from users who were deactivated or lost permission while offline are quarantined for owner review.
- Screens showing stock display data freshness.

Potential conflict cases and their resolution:

| Case | Resolution |
|---|---|
| Two devices selling the same remaining stock offline | Both sales accepted; stock goes negative and is flagged (D-021) |
| Same transfer received on two devices | Server state machine accepts the first; the second is rejected with a clear message |
| Employee deactivated while device offline | Commands quarantined for owner review; device session revoked on next sync |
| Product price changed on another device | Completed sales keep their snapshot price; concurrent price edits use version conflict |
| Same payment submitted twice | Idempotent on command ID; duplicate ignored |

### 5.12 Notifications and alerts

Potential alerts:

- Low stock.
- Negative stock (requires count/adjustment).
- Expiring products.
- Pending stock transfers.
- Unpaid customer balances.
- Supplier payment reminders.
- Failed synchronization.
- Unusual stock adjustments.

Notifications should be actionable, localized, and configurable. Avoid excessive notifications.

------------------------------------------------------------------------

## 6. Technical direction

### 6.1 Stack

| Layer | Choice | Status |
|---|---|---|
| Mobile application | Flutter, Android only for pilot | Confirmed (D-013, D-023) |
| State management | Riverpod | Confirmed |
| Routing | go_router | Confirmed |
| Architecture | Feature-based modular architecture | Confirmed |
| Local database | SQLite with Drift | Confirmed |
| Backend | NestJS (TypeScript) modular monolith | Confirmed (D-014) |
| ORM / query layer | Drizzle ORM | Confirmed (ADR 0003) |
| Main database | PostgreSQL, with row-level security as defense in depth | Confirmed (D-015) |
| API | REST + OpenAPI, Dart client generated from the contract | Confirmed |
| Authentication | Email or phone + one-time code by email (no SMS), device registration, PIN quick-switch on registered devices | Confirmed (ADR 0004); email provider to choose in slice 1 |
| Offline sync | synclane outbox on Drift, server idempotency, change feed | Confirmed (ADR 0001, D-028) |
| File storage | S3-compatible object storage | Later decision |
| Notifications | Platform notifications and/or SMS provider | Later decision |
| Hosting | Docker-based, portable; region/provider to choose before pilot | Open |

### 6.2 Flutter project organization

```text
lib/
  app/
    app.dart
    router/
    theme/
    localization/
    bootstrap/

  core/
    api/
    database/
    sync/
    auth/
    permissions/
    errors/
    network/
    storage/
    utils/
    widgets/

  features/
    onboarding/
    dashboard/
    businesses/
    branches/
    employees/
    products/
    inventory/
    stock_transfers/
    sales/
    purchases/
    customers/
    suppliers/
    bookkeeping/
    reports/
    settings/

  shared/
    models/
    widgets/
    constants/
```

Keep domain logic out of UI widgets. Use repositories and clearly defined data sources so online and local persistence can evolve without rewriting the presentation layer.

### 6.3 Backend architecture

A modular monolith is the starting point.

Backend modules:

- Authentication and users.
- Businesses and memberships.
- Branches and warehouses.
- Roles and permissions.
- Products and units.
- Inventory and stock ledger.
- Sales and returns.
- Purchases and suppliers.
- Customers and receivables.
- Bookkeeping and cash records.
- Reports.
- Notifications.
- Synchronization.

Use clear module boundaries and database transactions for operations that must be atomic. Microservices can be considered later if scale and operational needs justify them.

------------------------------------------------------------------------

## 7. Core data-model principles

The following are conceptual requirements, not a final database schema.

### 7.1 Tenant and business separation

```text
User
  └── BusinessMembership (many per user — D-020)
        └── Business
              ├── Branches / Warehouses
              ├── Products
              ├── Employees / Memberships
              └── Transactions
```

A user may belong to more than one business. A business owns its operational data.

Every business-owned record must be scoped to the correct business. Branch-specific records must also identify the relevant branch/location.

Enforce tenant boundaries in backend authorization and database query patterns, with PostgreSQL row-level security as a second line of defense. Never rely only on the mobile app to hide another business's data.

### 7.2 Important conceptual entities

- User
- Device
- Business
- BusinessMembership
- Branch / Location
- EmployeeAssignment
- Role
- Permission
- Product
- ProductCategory
- ProductUnit
- UnitConversion
- PriceList
- ProductPrice
- StockBalance
- StockMovement
- StockTransfer
- StockTransferLine
- Sale
- SaleLine
- Payment
- Purchase
- PurchaseLine
- Supplier
- Customer
- CustomerLedgerEntry
- SupplierLedgerEntry
- Expense
- CashAccount / CashSession
- CashMovement
- AuditLog
- SyncCommand / ChangeFeed

Do not create all these tables mechanically before defining workflows. Some may be combined or split after domain analysis.

### 7.3 Financial and quantity integrity

- Money: integer santim (`bigint`). Quantities: integer thousandths of the base unit. No binary floating point (ADR 0002).
- Preserve transaction-time product name, unit, conversion, and price snapshots.
- Keep historical records immutable or correct them through reversals/adjustments.
- Use unique transaction identifiers (UUIDv7) and human-readable per-device transaction numbers.
- Use database transactions for sale completion and corresponding stock changes.
- Prevent duplicate payment and sync submissions (idempotent command IDs).
- Define how cancelled, returned, and partially fulfilled transactions affect stock and balances.

### 7.4 Auditability

Record important actions with:

- Business.
- Branch, when applicable.
- Actor/user and device.
- Action type.
- Target record.
- Timestamp (device time and server receipt time).
- Relevant before/after values or structured change details.
- Reason, where required.

Do not allow ordinary users to erase completed financial or stock history without an auditable correction process.

------------------------------------------------------------------------

## 8. Security and administration requirements

- Secure authentication and session management.
- Server-side authorization on every protected operation.
- Business-level data isolation.
- Branch-level permissions.
- Secure credential storage on the device.
- Encryption in transit.
- Appropriate protection for locally stored sensitive data.
- Rate limiting and abuse protection (including OTP and PIN throttling).
- Audit logs for sensitive actions.
- Backup and restore strategy.
- Employee deactivation and session/device revocation.
- Data export and account closure policies.
- Avoid exposing supplier/customer contact data to unauthorized users.

For PIN access, use a secure credential design and appropriate throttling. A PIN only unlocks a user on an already-registered device; it is never sufficient for remote sign-in.

------------------------------------------------------------------------

## 9. MVP scope

### MVP (pilot release)

1. Business registration and setup.
2. Language selection; Ethiopian/Gregorian calendar.
3. Business profile and business type.
4. Multiple businesses per user, with switcher.
5. Branch and warehouse setup.
6. User and employee membership.
7. Basic roles and branch permissions.
8. Offline-first operation and synchronization.
9. Product catalog.
10. Multiple units and conversions.
11. Multiple price levels.
12. Opening stock.
13. Stock receiving and adjustments.
14. Sales supporting wholesale and retail.
15. Payment recording (cash, telebirr, CBE Birr, bank transfer, other; split payments).
16. Customer credit sales and debt collection.
17. Basic supplier records and payables.
18. Simple income and expense records.
19. Branch-specific dashboard.
20. Owner consolidated dashboard.
21. Basic sales and stock reports.
22. Audit trail for important transactions.

### Early follow-up release

- Stock transfers with dispatch and receipt.
- Returns.
- Cash reconciliation / cash drawers.
- Barcode scanning.
- Expiry tracking.

### Later enhancements

- Voice assistance in Amharic and Afaan Oromoo.
- Advanced analytics.
- Advanced purchasing and purchase orders.
- Batch/serial number tracking.
- Payment and messaging integrations (telebirr, CBE Birr APIs, SMS receipts).
- Receipt printer integrations.
- More advanced accounting.
- iOS and web owner dashboard.
- Optional integrations with external systems.

------------------------------------------------------------------------

## 10. Product discovery questions

Answered questions are marked with their decision. Do not assume answers to open questions.

### Business and onboarding

1. ~~Can one user own multiple separate businesses?~~ **Yes, with a business switcher (D-020).**
2. ~~Can a business have both shops and warehouses?~~ **Yes (D-029).**
3. ~~Can a warehouse sell directly?~~ **Yes, if its "can sell" switch is on (D-029).**
4. ~~Should merchants be able to add a new branch themselves?~~ **Yes, owners (and managers given the permission) (D-029).**
5. ~~Should business registration require a phone number, business name, address, or other details?~~ **Business name, owner phone, and a verified email are required; type, city, address and TIN are optional (D-030).**

### Sales

6. Should sales be recorded through a full POS cart, a simple quick-sale form, or both? *(Proposal: both — validate with merchants.)*
7. Should a sale support cash, bank transfer, mobile money, and split payments? *(Proposal: yes, recorded only — confirm with merchants.)*
8. ~~Should credit sales be included in the first release?~~ **Yes (D-022).**
9. Should receipts be printable, shareable, or both?
10. Should a sale require customer information, or should walk-in sales be possible without a customer profile? *Proposed: walk-in sales are possible; a customer is required only when something is left unpaid (D-040).*
11. Who can change prices or apply discounts?

### Inventory

12. ~~Should stock be allowed to become negative?~~ **Yes, flagged for resolution (D-021).**
13. Should stock receiving require a purchase record? *Proposed: purchases come in slice 7; until then, opening stock and adjustments (D-038).*
14. Should products support expiry dates and batches from the beginning? *Proposed: not in the pilot (D-038).*
15. Should the system track damaged, expired, or lost products separately? *Proposed: yes, as adjustment reasons (D-038).*
16. How should opening stock be entered? *Proposed: typed on the phone per location, with an optional cost (D-038).*
17. Should stock counts require manager approval? *Proposed: no, in the pilot; every count is audited (D-038).*

### Branches and transfers

18. Should stock transfers require approval before dispatch?
19. Should the destination branch confirm receipt?
20. How should partial receipt, missing goods, and damaged goods be handled?
21. Can employees work across branches during the same day?
22. Should cash balances be maintained per branch and per cash drawer?

### Employees and permissions

23. ~~Should the business owner be able to create custom roles?~~ **Not in the pilot: four templates, with per-person permission changes (D-031).**
24. ~~Should an employee log in with their own phone number, username, PIN, or a combination?~~ **Email or phone number, with a one-time code sent by email, once per device; then PIN (D-026).**
25. ~~Should shared devices support quick user switching?~~ **Yes, by PIN on registered devices (D-026).**
26. Should managers be able to see cost prices and profit?
27. Should sensitive actions require a manager PIN or approval?

### Bookkeeping

28. Should the first version include supplier payables? *(Customer debts: yes, D-022.)*
29. Should expenses be categorized with a predefined list and custom categories?
30. Should the application calculate estimated profit?
31. Should merchants record opening cash and closing cash each day?
32. Should each branch have one or more cash drawers/accounts?

### Localization and operations

33. ~~Should the Ethiopian calendar be supported alongside the Gregorian calendar?~~ **Yes (D-017).**
34. Should ETB be the initial/default currency? *(Assumed ETB-only for pilot; confirm.)*
35. Which local payment methods are most important?
36. How often do target merchants have no internet? *(Offline-first regardless; still measure during interviews.)*
37. ~~Is Android the only initial platform?~~ **Yes (D-023).**
38. ~~Should the app support low-end Android devices?~~ **Yes — Android 8+, ~2 GB RAM (D-023).**

### Commercial model

39. Will this be a paid subscription, free application, or freemium product?
40. Should pricing depend on number of branches, employees, or business size?

------------------------------------------------------------------------

## 11. Validation with real merchants

Before building a complete system, interview and observe representative users:

- At least a few Merkato wholesalers.
- Mini-market owners or managers.
- Small grocery owners.
- Cashiers and storekeepers who will use the app daily.

Ask them to demonstrate, rather than merely describe:

- How they receive a supplier delivery.
- How they record a purchase.
- How they sell a carton and individual pieces.
- How they set different prices.
- How they handle credit.
- How they count stock.
- How they know what money is available.
- How they transfer products to another shop.
- How they handle returns and mistakes.

Observe their existing notebooks, receipts, spreadsheets, and terminology—with permission. Do not assume their current workflows match a conventional ERP model.

Usability testing should measure whether users can complete core tasks without assistance, how long the tasks take, and where they become confused.

**Timing:** interviews should happen before the sales slice (slice 5) UI is finalized, using paper or clickable prototypes of the sale flow in Amharic.

------------------------------------------------------------------------

## 12. Development approach with Claude AI

Use Claude as a development partner, but do not ask it to generate the entire application in one prompt.

### Recommended workflow

1. Review this document and identify ambiguity.
2. Ask questions about one unresolved product area at a time.
3. Produce a concise feature specification for that area (`docs/slices/`).
4. Define user stories and acceptance criteria.
5. Define domain entities and business rules.
6. Review the database design before implementation.
7. Implement one vertical feature slice at a time.
8. Write unit tests for business rules.
9. Write integration tests for transactional workflows.
10. Test the UI with realistic merchant scenarios.
11. Update this document when a decision changes.

### Suggested Claude project instructions

> You are the senior product engineer and software architect for an Ethiopian merchant management platform.
>
> The product serves Merkato wholesalers, mini-markets, and small grocery shops. It supports wholesale and retail sales, multiple product units and conversions, multiple price levels, multiple branches and warehouses, branch-specific operational records, and employees assigned to multiple branches with branch-aware permissions.
>
> The product must be exceptionally easy to use for merchants with limited digital literacy. It must support Amharic, Afaan Oromoo, and English.
>
> Do not invent product decisions when requirements are unclear. Ask focused clarification questions and distinguish confirmed decisions from proposals.
>
> Do not generate the whole application at once. Work in small, reviewable feature slices. Before implementing a feature, provide its user flow, business rules, data model changes, API requirements, permissions, error states, and acceptance criteria.
>
> Prioritize data integrity, tenant isolation, auditability, offline resilience, and maintainable modular architecture.
>
> Preserve historical transaction data. Never silently rewrite completed sales, purchases, payments, or stock movements.
>
> Use the project specification as the source of truth. When a new decision is made, update the specification and identify any impact on previous architectural decisions.
>
> Do not add unnecessary complexity or speculative features to the MVP.

------------------------------------------------------------------------

## 13. Definition of a successful first release

The MVP should be considered ready for a pilot when a merchant can:

1. Register a business and configure its language and calendar.
2. Create a shop or warehouse.
3. Invite employees and assign branch-specific roles.
4. Add products with multiple units and price levels.
5. Record opening stock and receive new stock.
6. Sell products by carton or individual unit — with or without internet.
7. Record wholesale and retail sales.
8. Record payments, credit sales, and collect customer debts.
9. Record basic income and expenses.
10. Review branch-level sales and inventory.
11. Let the owner see consolidated business performance.
12. Trace important stock and financial changes to the responsible user.

Most importantly, a merchant should be able to complete common daily tasks without needing an employee or technical person to explain every screen.

------------------------------------------------------------------------

## 14. Current decision register

| ID | Decision | Status |
|---|---|---|
| D-001 | Target wholesalers, mini-markets, and small groceries | Confirmed |
| D-002 | Support wholesale and retail sales | Confirmed |
| D-003 | Support multiple units per product | Confirmed |
| D-004 | Support configurable unit conversion | Confirmed |
| D-005 | Support multiple price levels | Confirmed |
| D-006 | One business can have multiple branches/warehouses | Confirmed |
| D-007 | Each location has separate operational records | Confirmed |
| D-008 | Owner has consolidated business visibility | Confirmed |
| D-009 | Support stock transfers between locations | Confirmed (follow-up release) |
| D-010 | Employees can be assigned to multiple branches | Confirmed |
| D-011 | Permissions are role- and branch-aware | Confirmed |
| D-012 | Amharic, Afaan Oromoo, and English | Confirmed |
| D-013 | Flutter mobile application | Confirmed |
| D-014 | NestJS (TypeScript) backend, modular monolith | Confirmed (v0.5) |
| D-015 | PostgreSQL database | Confirmed |
| D-016 | Offline-first from day one | Confirmed (v0.5) — ADR 0001 |
| D-017 | Ethiopian + Gregorian calendar, Ethiopian default for am/om | Confirmed (v0.5) |
| D-018 | Local payment integrations | Open — pilot records methods only |
| D-019 | Subscription/pricing model | Open |
| D-020 | Users may own/belong to multiple businesses, with switcher | Confirmed (v0.5) |
| D-021 | Negative stock allowed and flagged | Confirmed (v0.5) |
| D-022 | Customer credit sales in MVP | Confirmed (v0.5) |
| D-023 | Android only for pilot; Android 8+, ~2 GB RAM | Confirmed (v0.5) |
| D-024 | Integer money (santim) and quantities (thousandths) | Confirmed (v0.5) — ADR 0002 |
| D-025 | Drizzle ORM + PostgreSQL RLS | Confirmed (v0.5) — ADR 0003 |
| D-026 | Sign in with email or phone; code by email only (no SMS); device registration; PIN quick-switch | Revised by D-036 (v0.5.4) — ADR 0004 |
| D-027 | Hosting provider and region | Open |
| D-028 | Client sync engine: synclane 1.0 on the app's Drift DB, `accountId` = business | Confirmed (v0.5.1) — ADR 0001 |
| D-029 | Locations are shops or warehouses, added by the owner; each has a "can sell" switch | Confirmed (v0.5.2) |
| D-030 | Registration: business name, owner phone, verified email required; type, city, address, TIN optional | Confirmed (v0.5.2) |
| D-031 | Roles: Owner, Manager, Cashier, Storekeeper templates, per location, with per-person permission changes; no custom roles in pilot | Confirmed (v0.5.2) |
| D-032 | Catalog management is a permission, `products.manage`: Owner and Manager templates, grantable to anyone by personal change | Confirmed (v0.5.3) |
| D-033 | One business price list by default; a business may turn on prices that differ by location | Confirmed (v0.5.3) |
| D-034 | Optional sales tax per business: name, rate, prices including it or not; products can be exempt | Confirmed (v0.5.3) |
| D-035 | Pilot catalog: up to 5 price levels set by the owner; no product images; no barcode field before scanning; one units list for every business type | Proposed (v0.5.3), not yet confirmed |
| D-036 | Each person has an email, phone (required) and password, and a PIN per phone. Sign in with email or phone and password; email codes only to create an account (owners and invited employees) and for a forgotten password; passwords of at least 6 characters | Confirmed (v0.5.4) — ADR 0004 |
| D-037 | Pilot email through Gmail (`vexonmailservice@gmail.com`) with an app password; a transactional provider on Vexon's domain before launch | Confirmed for the pilot (v0.5.4) |
| D-038 | Inventory: append-only movement ledger per location; counts recorded as differences; damaged/expired/lost as adjustment reasons; no count approval, batches or expiry in the pilot; low-stock level per product | Proposed (v0.5.5), going ahead unless changed |
| D-039 | Sales: one append-only command per completed sale, recorded as made even if the catalog changed; paid in full until slice 6; returns as reversing commands with a new `sales.return` permission; quarantine review moves from slice 10 to slice 5 | Proposed (slice 5 spec §11), going ahead unless changed |
| D-040 | Customers and credit: a ledger of entries per customer, one debt for the whole business; a customer is required only for credit; payments lower the total debt, not a chosen sale; optional credit limit checked on the phone; new permissions `sales.credit` and `customers.manage`; no due dates in the pilot | Proposed (slice 6 spec §11), going ahead unless changed |

------------------------------------------------------------------------

## 15. Immediate next step

Slices 0 to 3 and passwords (1b) are built and merged. Slice 4 is built and merged; it still needs a run on a phone. Next: slice 5, sales (`docs/slices/05-sales.md`).

------------------------------------------------------------------------

## 16. Delivery roadmap

Each slice begins with a spec in `docs/slices/NN-*.md` that is reviewed before code is written.

| # | Slice | Outcome |
|---|---|---|
| 0 | Foundation | Monorepo, docs, ADRs, Flutter + NestJS scaffolds, docker-compose, CI, localization shell (3 languages + calendar) |
| 1 | Identity & tenancy | Email/phone sign-in (code by email), devices, business create/switch, branches/warehouses, memberships, role templates, branch-scoped permissions, audit log |
| 2 | Sync engine | Drift schema, outbox, push/pull endpoints, change feed, idempotency, sync status UI |
| 3 | Catalog | Products, categories, units and versioned conversions, price lists |
| 4 | Inventory ledger | Opening stock, adjustments, stock count, balance projection, negative-stock flags, low-stock |
| 5 | Sales | Cart POS + quick sale, unit picker, price level, permissioned discount/override, split payments, receipt share |
| 6 | Customers & credit | Customer ledger, credit sale, partial payment, debt collection, statement |
| 7 | Purchases & suppliers | Direct receive, supplier ledger, payables, supplier payment |
| 8 | Money | Income/expense categories, daily cash summary |
| 9 | Dashboards & reports | Branch dashboard per profile, owner consolidated view, reports |
| 10 | Pilot hardening | Deactivation/revocation, backups, crash reporting, low-end performance, APK size |

Parallel track: merchant interviews and prototype testing (§11) before slice 5 UI is finalized.

------------------------------------------------------------------------

## 17. Architecture summary

See `docs/decisions/` for full ADRs.

- **0001 Offline-first sync** — UUIDv7 client IDs, append-only command outbox, idempotent server apply, versioned master data, server state machines, change feed, quarantine. Built on synclane (D-028).
- **0002 Integer money and quantity** — santim and thousandths; snapshot conversions and prices on every line.
- **0003 NestJS + Drizzle + RLS** — modular monolith; `business_id` on every tenant table; `SET LOCAL app.business_id` per request transaction.
- **0004 Authentication** — email or phone, one-time code by email, device registration with refresh tokens, PIN quick-switch on registered devices only.
