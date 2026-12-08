# ADR 0004 — Authentication: phone OTP, registered devices, PIN quick-switch

- **Status:** Proposed (v0.5, D-026) — to confirm in slice 1 spec
- **Date:** 2026-12-08

## Context

Merchants and staff identify by phone number; passwords are poorly suited to low-literacy users. Shops often share one phone or tablet among several staff. The app must work offline, so a user switch cannot always reach the server.

## Decision

- **Sign-in:** phone number (Ethio Telecom and Safaricom Ethiopia numbers, E.164 `+251…`) + one-time code by SMS. OTPs are short-lived, single-use, hashed at rest, and rate-limited per number and per IP.
- **Devices:** a successful sign-in registers the device and returns a short-lived access token and a long-lived, rotating refresh token, stored in Android Keystore-backed secure storage. Owners can see and revoke devices.
- **PIN quick-switch:** a user who has signed in on a device may set a 4–6 digit PIN to switch to their profile later on that same device, including offline. The PIN is stored only as a salted slow hash (e.g. Argon2id) on the device, with attempt throttling and lockout. A PIN never authenticates a remote sign-in.
- **Attribution:** every command records the acting user and device, whichever way the user unlocked.
- **Revocation:** on sync, the server rejects revoked devices/users; the device clears the affected user's session and local secrets. Commands made offline after revocation are quarantined (ADR 0001).
- **SMS provider:** to be selected in slice 1 (must deliver reliably to both Ethiopian operators; cost per message matters).

## Open

- Whether staff without their own phone may be created with a PIN only (spec §10 Q24).
- Whether sensitive actions need a manager PIN on the cashier's device (spec §10 Q27).
