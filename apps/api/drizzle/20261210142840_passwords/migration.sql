CREATE TABLE "sign_in_failures" (
	"id" uuid PRIMARY KEY,
	"identifier" text NOT NULL,
	"ip" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
ALTER TABLE "email_codes" ADD COLUMN "password_token_hash" text;--> statement-breakpoint
ALTER TABLE "email_codes" ADD COLUMN "password_token_expires_at" timestamp with time zone;--> statement-breakpoint
ALTER TABLE "email_codes" ADD COLUMN "password_token_used_at" timestamp with time zone;--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN "password_hash" text;--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN "password_changed_at" timestamp with time zone;--> statement-breakpoint
ALTER TABLE "email_codes" ADD CONSTRAINT "email_codes_password_token_hash_key" UNIQUE("password_token_hash");--> statement-breakpoint
CREATE INDEX "sign_in_failures_identifier_created_idx" ON "sign_in_failures" ("identifier","created_at");--> statement-breakpoint
CREATE INDEX "sign_in_failures_ip_created_idx" ON "sign_in_failures" ("ip","created_at");--> statement-breakpoint
-- Global like users: no tenant, no row-level security (slice 1b §6).
GRANT SELECT, INSERT, DELETE ON sign_in_failures TO app_user;
