import { z } from 'zod';

export const language = z.enum(['am', 'om', 'en']);

export const startSchema = z.strictObject({
  /** An email address or an Ethiopian mobile number. */
  identifier: z.string().trim().min(3).max(254),
  /** Language for a new account's email; an existing account uses its own. */
  language: language.default('am'),
});
export type StartBody = z.infer<typeof startSchema>;

export const startResponse = z.object({
  challengeId: z.uuid(),
  expiresIn: z.number().int().describe('Seconds until the code expires'),
  resendAfter: z.number().int().describe('Seconds before another code may be requested'),
});

export const deviceSchema = z.strictObject({
  /** Generated once per install on the device (UUIDv7). */
  id: z.uuid(),
  model: z.string().max(100).optional(),
  osVersion: z.string().max(50).optional(),
  appVersion: z.string().max(50).optional(),
});

export const verifySchema = z.strictObject({
  challengeId: z.uuid(),
  code: z.string().regex(/^\d{6}$/),
  device: deviceSchema,
  /** A new account's language (the one chosen on the welcome screen); ignored for existing accounts. */
  language: language.default('am'),
});
export type VerifyBody = z.infer<typeof verifySchema>;

export const publicUser = z.object({
  id: z.uuid(),
  email: z.email(),
  name: z.string().nullable(),
  phone: z.string().nullable(),
  language,
});

export const tokenPair = z.object({
  accessToken: z.string(),
  expiresIn: z.number().int().describe('Seconds until the access token expires'),
  refreshToken: z.string(),
});

export const verifyResponse = tokenPair.extend({ user: publicUser, isNewUser: z.boolean() });

export const refreshSchema = z.strictObject({ refreshToken: z.string().min(1).max(200) });
export type RefreshBody = z.infer<typeof refreshSchema>;

export const updateMeSchema = z
  .strictObject({
    name: z.string().trim().min(1).max(80),
    /** Ethiopian mobile number; `null` removes it. */
    phone: z.string().trim().max(20).nullable(),
    language,
  })
  .partial();
export type UpdateMeBody = z.infer<typeof updateMeSchema>;

export const errorBody = z.object({
  code: z.string(),
  message: z.string(),
  details: z.record(z.string(), z.unknown()).optional(),
});
