# Slice 1 — Identity & tenancy

- **Status:** Draft for review
- **Date:** 2026-12-08
- **Decisions used:** D-011, D-020, D-026 (ADR 0004), D-029, D-030, D-031
- **Changed by:** `01b-passwords.md` (2026-12-10): sign-in by password; email codes only for new accounts and forgotten passwords; phone required.
- **Depends on:** slice 0 (foundation). **Followed by:** slice 2 (sync engine on synclane).

## 1. Goal

An owner can sign up with a verified email, sign in later with that email or their phone number, create a business with shops and warehouses, invite employees by email, give them roles per location, and hand a shared shop phone between staff with a PIN. Every action is attributed to a person and a device.

## 2. Scope

**In:**
- sign-in with email or phone number; the one-time code always goes by email (no SMS)
- device registration
- PIN set-up and quick-switch on a registered device
- creating a business and switching between businesses
- locations: shops and warehouses, each with a "can sell" switch
- inviting employees by email
- role templates per location, plus per-person permission changes
- deactivating employees and revoking devices
- the audit log

**Out (later slices):**
- offline editing of this data: slice 2 brings it under synclane
- changing a user's email address
- transferring ownership
- custom named roles
- recovering an account when its email is lost (handled manually by support during the pilot)
- sensitive-action approval by manager PIN (Q27)

**Connectivity:** signing in, creating a business, and managing locations, employees or devices need a connection in this slice. These are rare owner tasks. The device caches the result read-only, so the app still opens, switches users and shows the business offline.

## 3. User flows

### 3.1 Owner sign-up
1. Choose a language (already built).
2. Enter an email address or a phone number. The app sends a 6-digit code to the account's email. A new account must start with an email, because a phone number alone has nowhere to send the code.
3. Enter the code. The device is registered.
4. A new user enters their name and phone number. Their language is taken from step 1.
5. With no business and no pending invitation, the user taps **Create business** and enters:
   - **required:** business name; business phone (prefilled from the owner's phone)
   - **optional:** business type (wholesale / mini-market / shop / other), city, address, TIN
   - **first location:** name (default "Main shop"); its code is suggested and can be edited
6. The owner sets a PIN (4–6 digits) and lands on Home.

### 3.2 Inviting an employee
1. Owner or manager opens **Employees → Add** and enters a name, email and, optionally, phone number.
2. They pick one or more locations, with a role for each, or "all locations" for a business-wide role.
3. Optionally, they switch individual permissions on or off.
4. The server stores the invitation and emails the employee: "<Business> invited you. Install the app and sign in with this email."
5. The employee signs in with that email (3.1, steps 1–4; afterwards they may use their phone number instead), sees the invitation, and taps **Accept**. They set a PIN.

### 3.3 Shared phone, quick-switch
- The lock screen shows a tile for each person who has signed in on this device and set a PIN. A PIN belongs to a person on a device, not to a business: after unlocking, the person goes to the business they last used.
- A person taps their tile and enters their PIN. This works offline.
- An owner can also turn on **Unlock with fingerprint** in settings (added during build). Their tile then asks for a fingerprint first, and the PIN pad stays below as a fallback. Turning it on warns that anyone whose fingerprint is saved on the phone can open the account, because Android fingerprints belong to the phone, not to a person in the app.
- **Use another account** runs email sign-in, which needs a connection.
- The app locks after inactivity (default 5 min, owner can change it) and on demand from the top bar. The owner picks 1, 2, 5, 10, 15 or 30 minutes in settings; the server accepts 1–60. It's a business setting: each phone uses the time of the business open on it, picks up a change the next time it opens that business online, and keeps the last known time offline.

### 3.4 Switching business
- The top bar shows the current business.
- The switcher lists every business the user is an active member of, with each one's pending sync count (from slice 2).
- Switching keeps the same user and needs no new sign-in or PIN. The server still checks their access to the business they switch to.

### 3.5 Owner administration
- **Locations:** add, rename, toggle "can sell", deactivate. A location can't be deleted once it has activity.
- **Employees:** edit assignments and permissions, deactivate, reactivate.
- **Devices:** list (model, last seen, who used it), revoke.

## 4. Business rules

1. **Identity is a verified email; the phone number is a second way to find the account** (D-026).
   - Emails match case-insensitively after trimming. Phones are stored in E.164 (`+2519…` or `+2517…`); local forms such as `09…` are accepted and normalized.
   - Each phone belongs to at most one user. The phone is not verified, because there's no SMS: typing it only sends a code to the email already on that account, so a wrong or claimed number can't be used to get in.
   - If a phone is already taken by another account, the user is told to sign in with email and contact support. This is handled manually in the pilot.
   - The sign-in response never reveals whether an email or phone exists. It always says "If this account exists, we sent a code to its email."
2. **Codes:**
   - 6 digits, valid 10 minutes, single use, hashed at rest
   - 5 wrong attempts invalidate the code
   - a resend is allowed after 60 s; at most 5 codes per email per hour and 20 per IP per hour
   - the response is the same whether or not the email or phone exists
   - limits count per account, whether it was reached by email or phone
3. **Tokens:**
   - access token: 15 minutes
   - refresh token: rotates on every use; expires after 90 days unused; reuse of an old token revokes the whole token family
   - tokens are stored in Android Keystore-backed storage
4. **An expired session doesn't stop work.** If the refresh token expires while offline, the user keeps working locally. Sync waits until they sign in again with email. Queued work is kept.
5. **PIN:**
   - stored only on the device, as a slow salted hash
   - 5 wrong tries lock it for 30 s, doubling on each further failure
   - 10 wrong tries in a row disable the PIN, and email sign-in is required
   - a PIN never signs anyone in on the server
   - biometric unlock is for owners only: people who are an owner of at least one business saved on this phone. Someone who stops being an owner has it turned off at their next unlock and uses the PIN. It is off by default, per person on this phone. It's stored with the PIN and goes with it: forgetting the PIN, signing out or ten wrong tries all remove it, and changing the PIN keeps it. It accepts only biometrics, never the phone's own screen lock. A match counts as the right PIN, so it clears wrong tries.
   - one PIN per person per device, for all of that person's businesses (changed during build: a PIN per business added a step and no protection, because the server checks business access anyway)
6. **Locations (D-029):**
   - kind is `shop` or `warehouse`; each has `can_sell` (default on for shops, off for warehouses)
   - only owners, and managers with `locations.manage`, add locations
   - codes: 2–4 uppercase letters or digits, unique per business; they can be edited until the location's first transaction because they appear in transaction numbers
7. **Roles (D-031):**
   - four templates: Owner, Manager, Cashier, Storekeeper
   - Owner is always business-wide; the others apply per location or business-wide
   - a person's permissions at a location are the union of their role templates there, plus or minus their personal changes
   - personal changes apply at every location the person is assigned to
8. **Owners:**
   - a business always has at least one active owner
   - only an owner can make or remove another owner
   - the last owner can't be deactivated or demoted
9. **Deactivation:**
   - keeps all history
   - stops the person's server access to that business at once, and removes their tile from every device on the next sync
   - their offline actions made after deactivation are quarantined (ADR 0001)
10. **Revoking a device** ends the sessions on it of everyone who belongs to that business; people on the phone who don't work there stay signed in, since one business can't sign out another's staff. On its next contact the device wipes that business's local data, including unsynced work, which the owner is warned about.
11. **Device codes:** a device gets a per-business code (`D01`, `D02`, …) the first time it is used in that business. Transaction numbers use it (`MK1-D03-000123`).
12. **Audit:** every write in this slice records the actor, the device, the action, and the before and after values, in the same transaction.

## 5. Permissions (initial catalogue)

`●` = granted by the template. Personal changes can add or remove any of these except `business.owner`.

| Permission | Owner | Manager | Cashier | Storekeeper |
|---|:-:|:-:|:-:|:-:|
| `sales.create` | ● | ● | ● | |
| `sales.discount` | ● | ● | | |
| `prices.change` | ● | ● | | |
| `costs.view` (cost price and profit) | ● | | | |
| `payments.customer_collect` | ● | ● | ● | |
| `payments.supplier_pay` | ● | ● | | |
| `expenses.record` | ● | ● | | |
| `stock.view` | ● | ● | ● | ● |
| `stock.receive` | ● | ● | | ● |
| `stock.adjust` | ● | ● | | ● |
| `stock.count` | ● | ● | | ● |
| `transfers.approve` | ● | ● | | |
| `reports.location` | ● | ● | | |
| `reports.consolidated` | ● | | | |
| `employees.manage` (non-owners at their own locations) | ● | ● | | |
| `locations.manage` | ● | | | |
| `devices.manage` | ● | | | |
| `data.export` | ● | | | |
| `business.owner` | ● | | | |

Slice 1 enforces only the identity and administration permissions. The others are recorded now and enforced by the slices that add those features.

## 6. Data model (PostgreSQL)

**Global tables (no tenant):**
- `users(id uuid pk, email text unique /* trimmed, lower-cased, enforced by a check */, email_verified_at, phone text unique null /* E.164, unverified */, name, language, created_at)`
- `email_codes(id, user_id null, email text, code_hash, purpose, expires_at, attempts, consumed_at, ip, created_at)`
- `devices(id uuid pk /* client-generated */, model, os_version, app_version, first_seen_at, last_seen_at)`
- `refresh_tokens(id, family_id, user_id, device_id, token_hash, expires_at, used_at, revoked_at)`

**Tenant tables** (all have `business_id` and an RLS policy in the same migration, ADR 0003):
- `businesses(id, name, type, phone, city, address, tin, lock_after_minutes, created_by, created_at, version)`. `lock_after_minutes` defaults to 5 and must be 1–60. RLS: `id = app.business_id`.
- `locations(id, business_id, kind, name, code, can_sell, active, created_at, version)`; unique `(business_id, code)`.
- `memberships(id, business_id, user_id, invited_email, invited_name, status /* invited|active|deactivated */, business_wide_role null, invited_by, created_at, version)`; unique `(business_id, invited_email)`.
- `membership_locations(business_id, membership_id, location_id, role)`; pk `(membership_id, location_id)`.
- `permission_overrides(business_id, membership_id, permission, granted bool)`; pk `(membership_id, permission)`.
- `business_devices(business_id, device_id, code, revoked_at, revoked_by)`; unique `(business_id, code)`.
- `audit_log(id, business_id, actor_user_id, device_id, action, entity, entity_id, before jsonb, after jsonb, occurred_at)`. Append-only: the application role has no `UPDATE`/`DELETE` on it.

IDs are UUIDv7, generated by the client for records the app creates (ADR 0001).

`membership_locations` and `permission_overrides` reference their membership and location through `(business_id, id)` composite keys, so a row can never mix two businesses. `businesses` carries `business_id = id` so every tenant table has the same RLS column. Policies, `FORCE ROW LEVEL SECURITY` and the `app_user` role are in the migration.

## 7. API

All endpoints are in the OpenAPI contract. Errors use one body shape: `{ code, message, details? }`.

| Method & path | Who | Notes |
|---|---|---|
| `POST /auth/code/start` | public | `{ identifier }` (email or phone) → `202` always; returns a `challengeId`. Rate-limited. |
| `POST /auth/code/verify` | public | `{ challengeId, code, device }` → tokens, user, memberships, pending invitations. |
| `POST /auth/refresh` | refresh token | Rotates the refresh token; detects reuse. |
| `POST /auth/logout` | user | Revokes this device's token family. |
| `PATCH /me` | user | Name, phone, language. |
| `POST /businesses` | user | Creates the business, first location, owner membership and device code in one transaction. |
| `GET /me/businesses` | user | Active memberships and pending invitations. |
| `POST /invitations/:id/accept` | invited user | The email must match. |
| `GET /businesses/:bid/access` | member | The caller's roles, personal changes, effective permissions per location, and this device's code (`D03`), plus the business's lock time. The app caches it for offline checks. |
| `PATCH /businesses/:bid` | owner | The details on receipts (name, phone, city, address, TIN) and the settings (`lockAfterMinutes`, 1–60; prices and tax in slice 3). Takes `version`, so a stale edit gets `412`. |
| `GET/POST/PATCH /businesses/:bid/locations` | `locations.manage` | |
| `GET/POST/PATCH /businesses/:bid/members` | `employees.manage` | Invite, assign, set personal changes, deactivate. |
| `GET /businesses/:bid/devices`, `POST …/:id/revoke` | `devices.manage` | |
| `GET /businesses/:bid/audit` | owner | Paged and filterable. |

Every request under `/businesses/:bid` checks for an active membership and sets `app.business_id` for RLS inside its transaction.

## 8. Mobile

- **Screens:**
  - sign-in entry (email or phone) and code entry
  - profile name
  - create business and pending invitations
  - set PIN, and the lock screen with user tiles
  - business switcher
  - settings → locations, employees (list, invite, edit), devices, my PIN
- **Storage:**
  - tokens in `flutter_secure_storage` (new dependency)
  - a read-only Drift cache of memberships, locations and permissions (`cached_*` tables). The server's answer replaces it whenever the app is online. A business stays on the phone while someone signed in here belongs to it. Removing a person's access drops their rows, and removing the phone drops the whole business for everyone. The user's profile isn't copied into it: it already lives with the session in secure storage (changed during build).
  - PIN hashes per user on this device
- **Hashing:** PBKDF2-HMAC-SHA256, run natively on Android through `cryptography_flutter` (new dependency). The target is about 300 ms per check. Each new PIN is timed on the phone and gets the number of rounds that takes about that long (10k–1M), which is stored with the PIN (decided during build).
  - Measured on a desktop CPU (`benchmark/pin_hash_core.dart`, compiled): pure-Dart PBKDF2 needs 2.7 s for 120k rounds, so it can't reach a useful strength on a phone. Pure-Dart Argon2id at 19 MiB, t=1 takes 280 ms there, and a low-end phone is several times slower. No native Argon2id exists for Flutter.
  - Still to do: run `flutter run --profile -t benchmark/pin_hash_benchmark.dart` on a 2 GB Android 8 phone to confirm native speed and the round count chosen there.
- **Language:** every new string is in en, am and om, and the ARB parity test enforces it.

## 9. Error states

| Situation | What the user sees |
|---|---|
| Wrong code | "Code is not correct", with the tries left |
| Expired code, or too many tries | "Request a new code" |
| Resend too soon | Countdown on the resend button |
| Phone not linked to any account | Same message as success (no enumeration); the hint says new accounts start with email |
| Phone already used by another account | "This number is linked to another account. Sign in with email or contact support." |
| No connection at sign-in | "Connect to the internet to sign in. Your saved work is safe." |
| Email didn't arrive | After 60 s: resend, plus a hint to check spam |
| Invitation for another email | Not shown. Invitations only appear for the signed-in email. |
| Membership deactivated | On next sync: "Your access to <business> was removed", then the user's tile is removed |
| Device revoked | "This phone was removed from <business>", then that business's data is wiped |
| Last owner demoted or deactivated | Blocked: "A business needs at least one owner" |
| Location code taken | Inline error with a suggestion |
| PIN locked | Countdown; after 10 failures, "Sign in with email" |

## 10. Acceptance criteria

1. A new user can sign up with email and code, then sign in on a second device by typing their phone number and the code from their email, create a business with one shop, set a PIN and reach Home, in each of am, om and en.
2. Starting a sign-in reveals nothing about whether an email or phone exists. Rate limits return `429` with `Retry-After`.
3. Reusing a rotated refresh token revokes that token family; the next refresh fails.
4. An invited cashier assigned to shop A gets `403` on shop B's endpoints, and RLS returns no rows when a query runs with another business's `app.business_id`.
5. Two people share a device. Each unlocks with their own PIN while in airplane mode, and audit entries made after reconnecting carry the right actor.
6. Deactivating the last owner is rejected. Deactivating a cashier ends their API access immediately.
7. Revoking a device makes its next refresh fail and its local business data get wiped.
8. Every write in this slice produces an audit row in the same transaction. A test proves the rollback removes both.
9. A user in two businesses can switch between them without signing in again or setting a second PIN.
10. The OpenAPI contract is regenerated; CI's drift check, unit tests and e2e tests pass.

### Where each criterion is proven

| # | Status | Evidence |
|---|---|---|
| 1 | Met | API: `auth.e2e-spec.ts` (sign-up by email; second device by phone, code to the email), `business.e2e-spec.ts` (business with its first shop). Phone: `second_device_flow_test.dart` runs sign-in → business → PIN → Home in am, om and en; `onboarding_flow_test.dart` covers the first sign-up. Not yet run on a real phone against a deployed API. |
| 2 | Met | `auth.e2e-spec.ts`: an unknown phone answers like a known one and sends nothing; resend within 60 s and a 21st code from one network address in an hour are `429` with `Retry-After`. The cap of 5 codes an hour per identifier has no test (it needs a controllable clock). |
| 3 | Met | `auth.e2e-spec.ts`: reuse revokes the family, and the successor fails too. |
| 4 | Partly | RLS half: `rls.e2e-spec.ts`. Endpoint half: a cashier gets `403` on business-wide admin routes (`business.e2e-spec.ts`) and location scoping is unit-tested (`permissions.spec.ts`), but slice 1 has no route limited to one shop. Shop B's `403` is tested with slice 2's first shop routes (sales, stock). |
| 5 | Partly | Phone: `lock_flow_test.dart` has both people unlock offline with their own PIN and get their own cached access. API: `business.e2e-spec.ts` has two people on one phone, and each audit row names its own actor and that device. Sending work made offline after reconnecting needs slice 2 sync (open item 3). |
| 6 | Met | `business.e2e-spec.ts`: last owner kept; a deactivated cashier gets `access_removed` at once. |
| 7 | Met | `business.e2e-spec.ts`: the revoked device gets `device_revoked` and its members' next refresh fails; someone else on that phone and other devices keep working. Phone: `offline_cache_test.dart` and `identity_cache_test.dart` wipe the business for everyone on `device_revoked`; a refused refresh signs that person out (`api_client_test.dart`), and signing out removes them from the cache (`offline_cache_test.dart`). |
| 8 | Met | Audit row per write (`business.e2e-spec.ts`); rollback removes both (`rls.e2e-spec.ts`). |
| 9 | Met | `lock_flow_test.dart`, `onboarding_flow_test.dart`: the switcher changes business with no new sign-in or PIN (PINs are per person, not per business). |
| 10 | Met | CI on every PR: lint, typecheck, unit, e2e, OpenAPI drift, Docker build; mobile analyze and tests. |

## 11. Open items (need a decision before or during build)

1. **Email provider.** Candidates: Amazon SES (cheapest), Postmark or Resend (best deliverability, simplest). Only the email address and the code leave our infrastructure. This is a product decision (AGENTS.md).
2. **Adoption risk.** Many Merkato cashiers and storekeepers may not have or use email. Check this in merchant interviews. The fallback would be owner-created PIN-only staff (Q24, option 2), which can be added later without a schema change.
3. **Per-actor authentication in sync (slice 2).** With `accountId` = business, one device queue holds several users' operations. Slice 2 must decide how each request proves its actor: each user's access token per operation, or a device token plus an actor checked against the business's device users.
4. **PIN hash algorithm.** Decided: native PBKDF2, calibrated per phone (section 8). Still to confirm on a 2 GB Android 8 phone.
5. **Wiping unsent work when a phone is removed (§4.10).** The cache is wiped today. synclane 1.0 has no way to delete one account's queued operations, so it needs that call upstream before slice 2 queues anything.
