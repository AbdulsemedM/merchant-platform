CREATE TYPE "feed_op" AS ENUM('upsert', 'delete');--> statement-breakpoint
CREATE TABLE "change_feed" (
	"business_id" uuid,
	"seq" bigint,
	"entity" text NOT NULL,
	"entity_id" uuid NOT NULL,
	"op" "feed_op" NOT NULL,
	"data" jsonb,
	"version" integer,
	"location_id" uuid,
	"actor_user_id" uuid,
	"device_id" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "change_feed_pkey" PRIMARY KEY("business_id","seq")
);
--> statement-breakpoint
CREATE TABLE "idempotency_keys" (
	"business_id" uuid,
	"key" text,
	"request_hash" bytea NOT NULL,
	"status" integer NOT NULL,
	"body" jsonb,
	"headers" jsonb DEFAULT '{}' NOT NULL,
	"actor_user_id" uuid,
	"device_id" uuid,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "idempotency_keys_pkey" PRIMARY KEY("business_id","key")
);
--> statement-breakpoint
CREATE TABLE "quarantined_commands" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"entity" text NOT NULL,
	"entity_id" uuid NOT NULL,
	"idempotency_key" text,
	"body" jsonb NOT NULL,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"reason" text NOT NULL,
	"details" jsonb,
	"occurred_at" timestamp with time zone,
	"received_at" timestamp with time zone DEFAULT now() NOT NULL,
	"reviewed_at" timestamp with time zone,
	"reviewed_by" uuid,
	"decision" text
);
--> statement-breakpoint
ALTER TABLE "businesses" ADD COLUMN "feed_seq" bigint DEFAULT 0 NOT NULL;--> statement-breakpoint
CREATE INDEX "change_feed_entity_idx" ON "change_feed" ("business_id","entity","seq");--> statement-breakpoint
CREATE INDEX "quarantined_commands_open_idx" ON "quarantined_commands" ("business_id","reviewed_at");--> statement-breakpoint
ALTER TABLE "change_feed" ADD CONSTRAINT "change_feed_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "change_feed" ADD CONSTRAINT "change_feed_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "change_feed" ADD CONSTRAINT "change_feed_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "idempotency_keys" ADD CONSTRAINT "idempotency_keys_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "idempotency_keys" ADD CONSTRAINT "idempotency_keys_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "idempotency_keys" ADD CONSTRAINT "idempotency_keys_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "quarantined_commands" ADD CONSTRAINT "quarantined_commands_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "quarantined_commands" ADD CONSTRAINT "quarantined_commands_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "quarantined_commands" ADD CONSTRAINT "quarantined_commands_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "quarantined_commands" ADD CONSTRAINT "quarantined_commands_reviewed_by_users_id_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "users"("id");--> statement-breakpoint
-- Row-level security and grants (ADR 0003). The feed and the idempotency keys are insert-only, like the audit log.
GRANT SELECT, INSERT ON change_feed, idempotency_keys TO app_user;--> statement-breakpoint
GRANT SELECT, INSERT, UPDATE ON quarantined_commands TO app_user;--> statement-breakpoint
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['change_feed', 'idempotency_keys', 'quarantined_commands'] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY tenant_isolation ON %I USING (business_id = app_business_id()) WITH CHECK (business_id = app_business_id())',
      t);
  END LOOP;
END $$;--> statement-breakpoint
-- Backfill: what slice 1 already wrote enters the feed, so phones pull it on their first sync.
-- `data` matches toBusinessResponse and toLocationResponse.
WITH existing AS (
  SELECT b.id AS business_id, 'business' AS entity, b.id AS entity_id, 0 AS ord, b.created_at AS at, b.version, NULL::uuid AS location_id,
    jsonb_build_object('id', b.id, 'name', b.name, 'type', b.type, 'phone', b.phone, 'city', b.city, 'address', b.address,
      'tin', b.tin, 'lockAfterMinutes', b.lock_after_minutes, 'version', b.version) AS data
  FROM businesses b
  UNION ALL
  SELECT l.business_id, 'locations', l.id, 1, l.created_at, l.version, l.id,
    jsonb_build_object('id', l.id, 'kind', l.kind, 'name', l.name, 'code', l.code, 'canSell', l.can_sell, 'active', l.active,
      'version', l.version)
  FROM locations l
)
INSERT INTO change_feed (business_id, seq, entity, entity_id, op, data, version, location_id)
SELECT business_id, row_number() OVER (PARTITION BY business_id ORDER BY ord, at, entity_id), entity, entity_id, 'upsert', data, version, location_id
FROM existing;--> statement-breakpoint
UPDATE businesses b SET feed_seq = coalesce((SELECT max(f.seq) FROM change_feed f WHERE f.business_id = b.id), 0);
