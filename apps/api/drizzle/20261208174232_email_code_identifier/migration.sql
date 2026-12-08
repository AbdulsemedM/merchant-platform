DROP INDEX "email_codes_user_created_idx";--> statement-breakpoint
ALTER TABLE "email_codes" ADD COLUMN "identifier" text NOT NULL;--> statement-breakpoint
CREATE INDEX "email_codes_identifier_created_idx" ON "email_codes" ("identifier","created_at");