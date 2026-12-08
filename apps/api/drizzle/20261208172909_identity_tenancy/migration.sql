CREATE TYPE "code_purpose" AS ENUM('sign_in');--> statement-breakpoint
CREATE TYPE "language" AS ENUM('am', 'om', 'en');--> statement-breakpoint
CREATE TYPE "business_type" AS ENUM('wholesale', 'mini_market', 'shop', 'other');--> statement-breakpoint
CREATE TYPE "location_kind" AS ENUM('shop', 'warehouse');--> statement-breakpoint
CREATE TYPE "membership_status" AS ENUM('invited', 'active', 'deactivated');--> statement-breakpoint
CREATE TYPE "role" AS ENUM('owner', 'manager', 'cashier', 'storekeeper');--> statement-breakpoint
CREATE TABLE "devices" (
	"id" uuid PRIMARY KEY,
	"model" text,
	"os_version" text,
	"app_version" text,
	"first_seen_at" timestamp with time zone DEFAULT now() NOT NULL,
	"last_seen_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "email_codes" (
	"id" uuid PRIMARY KEY,
	"user_id" uuid,
	"email" text,
	"code_hash" text NOT NULL,
	"purpose" "code_purpose" NOT NULL,
	"expires_at" timestamp with time zone NOT NULL,
	"attempts" integer DEFAULT 0 NOT NULL,
	"consumed_at" timestamp with time zone,
	"ip" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "refresh_tokens" (
	"id" uuid PRIMARY KEY,
	"family_id" uuid NOT NULL,
	"user_id" uuid NOT NULL,
	"device_id" uuid NOT NULL,
	"token_hash" text NOT NULL UNIQUE,
	"expires_at" timestamp with time zone NOT NULL,
	"used_at" timestamp with time zone,
	"revoked_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" uuid PRIMARY KEY,
	"email" text NOT NULL UNIQUE,
	"email_verified_at" timestamp with time zone,
	"phone" text UNIQUE,
	"name" text,
	"language" "language" DEFAULT 'am'::"language" NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "users_email_normalized" CHECK ("email" = lower(btrim("email"))),
	CONSTRAINT "users_phone_e164" CHECK ("phone" ~ '^\+251[79][0-9]{8}$')
);
--> statement-breakpoint
CREATE TABLE "audit_log" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"action" text NOT NULL,
	"entity" text NOT NULL,
	"entity_id" uuid NOT NULL,
	"before" jsonb,
	"after" jsonb,
	"occurred_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "business_devices" (
	"business_id" uuid,
	"device_id" uuid,
	"code" integer NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"revoked_at" timestamp with time zone,
	"revoked_by" uuid,
	CONSTRAINT "business_devices_pkey" PRIMARY KEY("business_id","device_id"),
	CONSTRAINT "business_devices_code_key" UNIQUE("business_id","code")
);
--> statement-breakpoint
CREATE TABLE "businesses" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"name" text NOT NULL,
	"type" "business_type",
	"phone" text NOT NULL,
	"city" text,
	"address" text,
	"tin" text,
	"created_by" uuid NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "businesses_business_id_is_id" CHECK ("business_id" = "id"),
	CONSTRAINT "businesses_name_present" CHECK (length(btrim("name")) > 0)
);
--> statement-breakpoint
CREATE TABLE "locations" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"kind" "location_kind" NOT NULL,
	"name" text NOT NULL,
	"code" text NOT NULL,
	"can_sell" boolean NOT NULL,
	"active" boolean DEFAULT true NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "locations_business_code_key" UNIQUE("business_id","code"),
	CONSTRAINT "locations_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "locations_code_format" CHECK ("code" ~ '^[A-Z0-9]{2,4}$')
);
--> statement-breakpoint
CREATE TABLE "membership_locations" (
	"business_id" uuid NOT NULL,
	"membership_id" uuid,
	"location_id" uuid,
	"role" "role" NOT NULL,
	CONSTRAINT "membership_locations_pkey" PRIMARY KEY("membership_id","location_id"),
	CONSTRAINT "membership_locations_not_owner" CHECK ("role" <> 'owner')
);
--> statement-breakpoint
CREATE TABLE "memberships" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"user_id" uuid,
	"invited_email" text NOT NULL,
	"invited_name" text,
	"status" "membership_status" NOT NULL,
	"business_wide_role" "role",
	"invited_by" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "memberships_business_email_key" UNIQUE("business_id","invited_email"),
	CONSTRAINT "memberships_business_user_key" UNIQUE("business_id","user_id"),
	CONSTRAINT "memberships_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "memberships_active_has_user" CHECK ("status" = 'invited' or "user_id" is not null)
);
--> statement-breakpoint
CREATE TABLE "permission_overrides" (
	"business_id" uuid NOT NULL,
	"membership_id" uuid,
	"permission" text,
	"granted" boolean NOT NULL,
	CONSTRAINT "permission_overrides_pkey" PRIMARY KEY("membership_id","permission"),
	CONSTRAINT "permission_overrides_not_owner" CHECK ("permission" <> 'business.owner')
);
--> statement-breakpoint
CREATE INDEX "email_codes_user_created_idx" ON "email_codes" ("user_id","created_at");--> statement-breakpoint
CREATE INDEX "email_codes_ip_created_idx" ON "email_codes" ("ip","created_at");--> statement-breakpoint
CREATE INDEX "refresh_tokens_family_idx" ON "refresh_tokens" ("family_id");--> statement-breakpoint
CREATE INDEX "refresh_tokens_user_device_idx" ON "refresh_tokens" ("user_id","device_id");--> statement-breakpoint
CREATE INDEX "audit_log_business_occurred_idx" ON "audit_log" ("business_id","occurred_at");--> statement-breakpoint
CREATE INDEX "memberships_user_idx" ON "memberships" ("user_id");--> statement-breakpoint
CREATE INDEX "memberships_invited_email_idx" ON "memberships" ("invited_email");--> statement-breakpoint
ALTER TABLE "email_codes" ADD CONSTRAINT "email_codes_user_id_users_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE;--> statement-breakpoint
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_user_id_users_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE;--> statement-breakpoint
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id") ON DELETE CASCADE;--> statement-breakpoint
ALTER TABLE "audit_log" ADD CONSTRAINT "audit_log_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "audit_log" ADD CONSTRAINT "audit_log_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "audit_log" ADD CONSTRAINT "audit_log_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "business_devices" ADD CONSTRAINT "business_devices_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "business_devices" ADD CONSTRAINT "business_devices_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "business_devices" ADD CONSTRAINT "business_devices_revoked_by_users_id_fkey" FOREIGN KEY ("revoked_by") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "businesses" ADD CONSTRAINT "businesses_created_by_users_id_fkey" FOREIGN KEY ("created_by") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "locations" ADD CONSTRAINT "locations_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "membership_locations" ADD CONSTRAINT "membership_locations_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "membership_locations" ADD CONSTRAINT "membership_locations_membership_fkey" FOREIGN KEY ("business_id","membership_id") REFERENCES "memberships"("business_id","id") ON DELETE CASCADE;--> statement-breakpoint
ALTER TABLE "membership_locations" ADD CONSTRAINT "membership_locations_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_user_id_users_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_invited_by_users_id_fkey" FOREIGN KEY ("invited_by") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "permission_overrides" ADD CONSTRAINT "permission_overrides_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "permission_overrides" ADD CONSTRAINT "permission_overrides_membership_fkey" FOREIGN KEY ("business_id","membership_id") REFERENCES "memberships"("business_id","id") ON DELETE CASCADE;--> statement-breakpoint
-- ---------------------------------------------------------------------------
-- Row-level security (ADR 0003). Hand-written; drizzle-kit does not manage it.
-- The API runs every request inside a transaction that does
--   set_config('app.business_id' | 'app.user_id' | 'app.user_email', …, true)
--   SET LOCAL ROLE app_user
-- so policies apply even when the connecting role is a superuser or owner.
-- ---------------------------------------------------------------------------
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_user') THEN
    CREATE ROLE app_user NOLOGIN;
  END IF;
END $$;--> statement-breakpoint
GRANT app_user TO CURRENT_USER;--> statement-breakpoint
GRANT USAGE ON SCHEMA public TO app_user;--> statement-breakpoint
GRANT SELECT, INSERT, UPDATE, DELETE ON
  users, email_codes, devices, refresh_tokens,
  businesses, locations, memberships, membership_locations, permission_overrides, business_devices
  TO app_user;--> statement-breakpoint
GRANT SELECT, INSERT ON audit_log TO app_user;--> statement-breakpoint
CREATE FUNCTION app_business_id() RETURNS uuid LANGUAGE sql STABLE
  AS $$ SELECT nullif(current_setting('app.business_id', true), '')::uuid $$;--> statement-breakpoint
CREATE FUNCTION app_user_id() RETURNS uuid LANGUAGE sql STABLE
  AS $$ SELECT nullif(current_setting('app.user_id', true), '')::uuid $$;--> statement-breakpoint
CREATE FUNCTION app_user_email() RETURNS text LANGUAGE sql STABLE
  AS $$ SELECT nullif(current_setting('app.user_email', true), '') $$;--> statement-breakpoint
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['businesses', 'locations', 'memberships', 'membership_locations',
                           'permission_overrides', 'business_devices', 'audit_log'] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY tenant_isolation ON %I USING (business_id = app_business_id()) WITH CHECK (business_id = app_business_id())',
      t);
  END LOOP;
END $$;--> statement-breakpoint
-- Outside a business context a user can read their own memberships and invitations…
CREATE POLICY own_memberships ON memberships FOR SELECT
  USING (user_id = app_user_id() OR (status = 'invited' AND invited_email = app_user_email()));--> statement-breakpoint
-- …and the businesses those point to (business switcher, pending invitations).
CREATE POLICY member_businesses ON businesses FOR SELECT
  USING (id IN (SELECT m.business_id FROM memberships m));
