import { z } from 'zod';

export type Identifier = { kind: 'email'; value: string } | { kind: 'phone'; value: string };

const email = z.email();

/**
 * Ethiopian mobile numbers to E.164: `+2519…`/`+2517…` (Ethio Telecom /
 * Safaricom). Accepts `09…`, `9…`, `2519…`, `+2519…`, with spaces, dashes,
 * dots or brackets. Returns null for anything else.
 */
export function normalizePhone(raw: string): string | null {
  const digits = raw.trim().replace(/[\s\-().]/g, '');
  const m = /^(?:\+?251|0)?([79]\d{8})$/.exec(digits);
  return m ? `+251${m[1]}` : null;
}

export function normalizeEmail(raw: string): string | null {
  const value = raw.trim().toLowerCase();
  return email.safeParse(value).success ? value : null;
}

/** What a person types on the sign-in screen: an email or a phone number. */
export function parseIdentifier(raw: string): Identifier | null {
  if (raw.includes('@')) {
    const value = normalizeEmail(raw);
    return value ? { kind: 'email', value } : null;
  }
  const value = normalizePhone(raw);
  return value ? { kind: 'phone', value } : null;
}
