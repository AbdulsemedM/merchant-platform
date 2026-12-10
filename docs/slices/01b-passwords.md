# Slice 1b — Passwords, and email only when needed

- **Status:** Decided by the product owner on 2026-12-10 (§11). Ready to build.
- **Date:** 2026-12-10
- **Decisions used:** D-036 and D-037 (made for this slice), D-026 as revised (ADR 0004), D-030, D-031
- **Changes:** slice 1 (`01-identity-tenancy.md`) §3.1, §3.2, §4.1–4.2, §6, §7 and §8. Where they differ, this spec wins.

## 1. Goal

Signing in no longer needs an email every time. Each person has an email, a phone number, a password and, on each phone, a PIN:
- the **password** signs in, with the email or the phone number;
- the **email** gets a code only to prove it is theirs: when the account is created (also by an invited employee), and when they forgot their password;
- the **PIN** unlocks the app on a phone they already signed in on, offline too (unchanged).

Email codes are sent through Gmail for the pilot (D-037).

## 2. Scope

**In:**
- password sign-in with email or phone; password rules and limits on wrong tries
- account creation: email code, then name, phone (required) and password
- forgot password: email code, then a new password
- change password in Settings (current password needed)
- accounts with no password yet (everyone today, and anyone who stops after the code) set one after their next code
- a Gmail mailer for codes and invitations, in am, om and en; the log mailer stays for development and tests

**Out:**
- SMS, social sign-in, passkeys
- signing out other phones when the password changes (owners already revoke phones, slice 1 §3.5)
- a transactional email provider on Vexon's own domain (before launch, §11)

## 3. User flows

### 3.1 Signing in
1. The sign-in screen asks for an email or phone number and a password.
2. Right: the phone is registered and the person goes on as today (business, PIN, Home). No email is sent.
3. Wrong: "The email, phone or password is not correct." The answer is the same whether the account doesn't exist, has no password yet, or the password is wrong.
4. The screen has **Forgot password?** and **Create account**.

### 3.2 Creating an account (owners, and employees who were invited)
1. **Create account**: the person types their email. A 6-digit code is sent to it (slice 1 rules, §4.2).
2. They type the code. The email is now proven, and the phone is registered.
3. They enter their name, phone number (required) and a password, typed twice.
4. They create a business, or see the invitation waiting for this email and accept it (slice 1 §3.1 step 5, §3.2 step 5). Then they set a PIN.

An invitation email says: "<Business> invited you to Vexon. Install the app, tap Create account, and use this email." If the person already has an account, they just sign in and find the invitation.

### 3.3 Forgot password
1. **Forgot password?**: the person types their email or phone number. The code goes to the account's email; the screen says "If this account exists, we sent a code to its email." (as today).
2. They type the code, then a new password, typed twice. They are signed in on this phone.

### 3.4 No password yet
Anyone signed in by a code whose account has no password must choose one before going on (§3.2 step 3 or §3.3 step 2). People already signed in on a phone keep working; they set a password the next time they sign in, through **Forgot password?**.

### 3.5 Changing the password
Settings → **Change password**: current password, new password twice. Needs a connection.

## 4. Business rules

1. **Password:** at least 6 characters, at most 128. Any letters, Ethiopic included; no rules about digits or symbols. The most common passwords (`123456`, `111111`, `password`, `qwerty` and similar, a short list kept in the API) are refused. Leading and trailing spaces are kept: a password is exactly what was typed.
2. **Stored** only as a slow salted hash on the server: scrypt (N = 2^15, r = 8, p = 3, 16-byte salt), the parameters stored with the hash so they can be raised later. Never logged, never returned.
3. **Wrong tries:** 10 failed sign-ins for one account (by email or phone) within 15 minutes block that account's password sign-in until 15 minutes after the first of them: `429` with `Retry-After`. 50 failures from one network address in 15 minutes block that address the same way. A successful sign-in doesn't reset the count. "Forgot password?" still works while blocked.
4. **No account discovery:** an unknown email or phone takes as long and answers the same as a wrong password (a dummy hash is checked).
5. **Codes** keep slice 1's rules (6 digits, 10 minutes, 5 tries, resend after 60 s, 5 per hour per account, 20 per hour per address). A correct code signs the person in, as before, and the answer says whether the account has a password.
6. **Setting a password** needs one of:
   - the current password (Change password);
   - a **password token** that came with a correct code: single use, valid 15 minutes, only for the account the code was sent to (new accounts, Forgot password).

   Setting it doesn't sign out other phones.
7. **Phone required:** a new account can't continue without a phone number (§3.2 step 3). The phone stays unverified and unique (slice 1 §4.1), and it can be changed but not removed.
8. **PIN:** unchanged (slice 1 §4.5). The PIN never signs in on the server, and the password never unlocks the lock screen.

## 5. Permissions

None new. Everything here is about the person's own account.

## 6. Data model (PostgreSQL)

- `users.password_hash text null`: `scrypt$<N>$<r>$<p>$<salt>$<hash>` (base64); null until set.
- `users.password_changed_at timestamptz null`.
- `email_codes.password_token_hash text null`, `email_codes.password_token_expires_at`, `email_codes.password_token_used_at`: the token given with a correct code (§4.6).
- `sign_in_failures(id, identifier, ip, created_at)`: wrong password tries, for §4.3. Rows older than a day can be deleted.

## 7. API

| Method & path | Who | Notes |
|---|---|---|
| `POST /auth/password/sign-in` | public | `{ identifier, password, device }` → the same answer as `POST /auth/code/verify`. Wrong or unknown: `401 invalid_credentials`. Too many: `429 too_many_requests`. |
| `POST /auth/code/verify` | public | Unchanged, plus `hasPassword` and, after a correct code, `passwordToken`. |
| `PUT /me/password` | user | `{ password, currentPassword? , passwordToken? }`: one of the two is required. `204`. Errors: `400 password_too_short`, `400 password_too_common`, `401 invalid_credentials` (wrong current password), `400 password_token_invalid`. |
| `PATCH /me` | user | Unchanged, except that `phone` can't be set to null once set: `400 phone_required`. |

## 8. Mobile

- **Screens:**
  - sign-in: email or phone, password (shown or hidden), **Sign in**, **Forgot password?**, **Create account**
  - create account: email → code → name, phone and password (typed twice)
  - forgot password: email or phone → code → new password (typed twice)
  - Settings → **Change password**
- The code screen is shared by create account and forgot password. After it, the app asks for whatever is missing: name and phone for a new account, a password for any account without one.
- The password is sent once and never stored on the phone. The lock screen still uses the PIN.
- The password step after a code is kept in memory with its token. If the app is closed before it, the person carries on and sets a password later through **Forgot password?** (§3.4). If the token expires on the screen, **Send a new code** gets a fresh one without leaving the step.
- A wrong current password is a `401 invalid_credentials`: the app doesn't treat it as an expired session (no token refresh, no retry), so each wrong try counts once.
- Every new string is in en, am and om.

## 9. Error states

| Situation | What the person sees |
|---|---|
| Wrong email, phone or password | "The email, phone or password is not correct." with **Forgot password?** |
| Too many wrong tries | "Too many tries. Try again in N minutes, or use Forgot password?" |
| Password shorter than 6 | Under the field, before sending |
| A very common password | "This password is too easy to guess." |
| The two passwords differ | Under the second field, before sending |
| Wrong current password | Under the field |
| Password token expired | "Start again: request a new code." |
| No connection | "No connection" (sign-in, create account and passwords need one; the PIN doesn't) |
| Code email not received | **Send again** after 60 s, and a hint to check spam |

## 10. Acceptance criteria

1. A new person creates an account with their email and the code, enters name, phone and password, creates a business, sets a PIN and reaches Home, in am, om and en.
2. They sign in on a second phone with their phone number and password, and no email is sent.
3. A wrong password and an unknown account give the same answer; after 10 wrong tries the account is blocked for 15 minutes (`429`), and Forgot password still works.
4. Forgot password: the code, a new password, signed in; the old password no longer works.
5. A password token works once, only within 15 minutes, only for its account. Setting a password without it or the current password is refused.
6. Passwords shorter than 6, or very common, are refused by the app and the API.
7. A person who had no password is asked for one after their next code, and can't skip it.
8. An invited employee gets the invitation email, creates their account with that email, sets a password and accepts the invitation.
9. The password is stored only as a scrypt hash; it never appears in logs, answers or the phone's storage.
10. With the Gmail settings present, codes and invitations arrive by email in the person's language; without them, the log mailer is used. The OpenAPI contract is regenerated, and CI passes.

## 11. Decisions (2026-12-10)

Answered by the product owner:
1. **Passwords (D-036):** each person has an email, phone and password, and a PIN per phone. Email codes only to create an account (owners and invited employees) and for a forgotten password; not on a new phone.
2. **Password rule:** at least 6 characters.
3. **Phone:** required.
4. **Email for the pilot (D-037):** Gmail (`vexonmailservice@gmail.com`) through its mail server with an app password. Gmail sends to about 500 people a day, and mail from a `gmail.com` address may land in spam.

Proposals that stand unless changed: the wrong-try limits (§4.3), scrypt and its parameters (§4.2), the common-password list.

Still open: a transactional email provider on Vexon's own domain before launch (replaces slice 1 §11.1).
