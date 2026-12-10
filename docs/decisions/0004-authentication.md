# ADR 0004 — Authentication: email or phone with a password, email codes to prove the email, registered devices, PIN quick-switch

- **Status:** Accepted (v0.5.2, D-026), revised 2026-12-10 (v0.5.4, D-036): passwords added. Replaces the phone + SMS proposal.
- **Date:** 2026-12-08; revised 2026-12-10

## Context

Shops often share one phone among several staff, and the app must work offline, so switching users can't always reach the server. Passwords suit low-literacy users poorly. The first proposal used phone number plus SMS code. The product owner chose a **verified email** as the identity for owners and staff instead, with the phone number as a second way to sign in. There is no SMS provider: email delivery is cheap and reliable, and it avoids depending on Ethiopian SMS providers.

## Revision (2026-12-10, D-036)

Sending a code on every sign-in proved too much: the product owner wants each person to have an email, phone and password, with the PIN per phone unchanged. So:
- **Sign-in** is the email or phone number and a **password**, with no email sent. Wrong tries are limited per account and per network address, and the answer never shows whether an account exists.
- **Email codes** now only prove the email: when an account is created (by an owner or an invited employee) and when the password is forgotten. A correct code still signs in, and gives a single-use token to set a password.
- Passwords: at least 6 characters, very common ones refused, stored as scrypt hashes on the server.
- The phone number is required, still unique and unverified.
- Email goes through Gmail in the pilot (D-037).

Details: `docs/slices/01b-passwords.md`. The text below is the original decision; where they differ, this revision wins.

## Decision

- **Sign-in:** the user types an email address **or** a phone number, and receives a 6-digit one-time code **by email** at the account's verified address. An account is always created with an email. The phone is unique per user and unverified; it only locates the account, so a claimed or mistyped number can't grant access. Codes:
  - are short-lived, single-use, and hashed at rest
  - are rate-limited per email and per IP
  - give no sign of whether an account exists, for email or phone
- **Devices:** a successful sign-in registers the device. It returns a 15-minute access token and a rotating refresh token, stored in Android Keystore-backed secure storage. Reuse of a rotated token revokes the whole token family. Owners can see and revoke devices.
- **PIN quick-switch:** a user who signed in on a device sets a 4–6 digit PIN to unlock their profile later on that device, including offline. The PIN is stored only as a salted slow hash on the device (Argon2id or PBKDF2, chosen by benchmark on a 2 GB device). Attempts are throttled with a lockout. A PIN never signs anyone in on the server.
- **Attribution:** every command records the acting user and device, however the user unlocked.
- **Revocation:** on sync, the server refuses revoked devices and users. The device clears the affected sessions and local data. Commands made offline after revocation are quarantined (ADR 0001).
- **Email provider:** Gmail in the pilot (D-037); a transactional provider before launch. It handles only email addresses, codes and invitations.

## Consequences

- Every employee needs an email address they can open at least once per device. This is an adoption risk to check in merchant interviews. PIN-only staff created by the owner remain a possible later addition (spec §10 Q24).
- No SMS provider is needed for the pilot.
- Phone numbers are unverified, so a number claimed by the wrong account is resolved by support during the pilot.

## Open

- Whether sensitive actions need a manager PIN on the cashier's device (spec §10 Q27).
