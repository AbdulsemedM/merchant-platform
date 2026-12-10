import { z } from 'zod';

/** An optional setting where an empty value (`MAIL_FROM=` in a .env file) means unset. */
const optionalText = () => z.preprocess((v) => (v === '' ? undefined : v), z.string().min(1).optional());

/** Environment variables the API needs. Validated once at startup. */
export const envSchema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    PORT: z.coerce.number().int().positive().default(3000),
    DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
    /** Pool size per API instance. Keep small: Postgres connections are expensive. */
    DATABASE_POOL_MAX: z.coerce.number().int().positive().default(10),
    /** HS256 key for access tokens: at least 32 bytes (`openssl rand -base64 32`). */
    JWT_SECRET: z.string().min(32),
    /**
     * Outgoing mail (D-037): Gmail with an app password in the pilot,
     * `smtp.gmail.com` on 465. Without SMTP_HOST, codes go to the log; production refuses to start without it.
     */
    SMTP_HOST: optionalText(),
    SMTP_PORT: z.coerce.number().int().positive().default(465),
    SMTP_USER: optionalText(),
    SMTP_PASSWORD: optionalText(),
    /** `Vexon <vexonmailservice@gmail.com>`; defaults to SMTP_USER. */
    MAIL_FROM: optionalText(),
  })
  .superRefine((env, ctx) => {
    if (env.NODE_ENV === 'production' && !env.SMTP_HOST) {
      ctx.addIssue({ code: 'custom', path: ['SMTP_HOST'], message: 'Production needs a mail server' });
    }
    if (env.SMTP_HOST) {
      for (const key of ['SMTP_USER', 'SMTP_PASSWORD'] as const) {
        if (!env[key]) ctx.addIssue({ code: 'custom', path: [key], message: `Needed with SMTP_HOST` });
      }
    }
  });

export type Env = z.infer<typeof envSchema>;
