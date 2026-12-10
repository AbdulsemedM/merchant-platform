CREATE TABLE "stock_balances" (
	"business_id" uuid NOT NULL,
	"location_id" uuid,
	"product_id" uuid,
	"quantity_milli" bigint NOT NULL,
	"version" integer NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "stock_balances_pkey" PRIMARY KEY("location_id","product_id")
);
--> statement-breakpoint
CREATE TABLE "stock_count_lines" (
	"count_id" uuid,
	"business_id" uuid NOT NULL,
	"product_id" uuid,
	"counted_milli" bigint NOT NULL,
	"expected_milli" bigint NOT NULL,
	"product_unit_id" uuid NOT NULL,
	"entered_milli" bigint NOT NULL,
	CONSTRAINT "stock_count_lines_pkey" PRIMARY KEY("count_id","product_id"),
	CONSTRAINT "stock_count_lines_counted" CHECK ("counted_milli" >= 0)
);
--> statement-breakpoint
CREATE TABLE "stock_counts" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"scope" text NOT NULL,
	"category_id" uuid,
	"note" text,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"started_at" timestamp with time zone NOT NULL,
	"finished_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "stock_counts_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "stock_counts_scope" CHECK ("scope" in ('all', 'category', 'picked'))
);
--> statement-breakpoint
CREATE TABLE "stock_movements" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"product_id" uuid NOT NULL,
	"kind" text NOT NULL,
	"reason" text,
	"quantity_milli" bigint NOT NULL,
	"product_unit_id" uuid NOT NULL,
	"unit_key" text,
	"unit_name" text,
	"factor_milli" bigint NOT NULL,
	"entered_milli" bigint NOT NULL,
	"unit_cost_santim" bigint,
	"note" text,
	"count_id" uuid,
	"balance_version" integer NOT NULL,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"occurred_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "stock_movements_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "stock_movements_kind" CHECK ("kind" in ('opening', 'adjustment', 'count')),
	CONSTRAINT "stock_movements_nonzero" CHECK ("quantity_milli" <> 0),
	CONSTRAINT "stock_movements_unit_named" CHECK (("unit_key" is null) <> ("unit_name" is null)),
	CONSTRAINT "stock_movements_reason" CHECK (("kind" = 'adjustment') = ("reason" is not null)),
	CONSTRAINT "stock_movements_cost" CHECK ("unit_cost_santim" is null or ("kind" = 'opening' and "unit_cost_santim" >= 0)),
	CONSTRAINT "stock_movements_count" CHECK (("kind" = 'count') = ("count_id" is not null))
);
--> statement-breakpoint
ALTER TABLE "products" ADD COLUMN "low_stock_milli" bigint;--> statement-breakpoint
CREATE UNIQUE INDEX "stock_movements_opening_key" ON "stock_movements" ("location_id","product_id") WHERE "kind" = 'opening';--> statement-breakpoint
CREATE INDEX "stock_movements_history_idx" ON "stock_movements" ("location_id","product_id","created_at");--> statement-breakpoint
ALTER TABLE "stock_balances" ADD CONSTRAINT "stock_balances_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "stock_balances" ADD CONSTRAINT "stock_balances_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_balances" ADD CONSTRAINT "stock_balances_product_fkey" FOREIGN KEY ("business_id","product_id") REFERENCES "products"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_count_lines" ADD CONSTRAINT "stock_count_lines_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "stock_count_lines" ADD CONSTRAINT "stock_count_lines_count_fkey" FOREIGN KEY ("business_id","count_id") REFERENCES "stock_counts"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_count_lines" ADD CONSTRAINT "stock_count_lines_product_fkey" FOREIGN KEY ("business_id","product_id") REFERENCES "products"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_counts" ADD CONSTRAINT "stock_counts_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "stock_counts" ADD CONSTRAINT "stock_counts_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "stock_counts" ADD CONSTRAINT "stock_counts_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "stock_counts" ADD CONSTRAINT "stock_counts_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_product_fkey" FOREIGN KEY ("business_id","product_id") REFERENCES "products"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_unit_fkey" FOREIGN KEY ("business_id","product_unit_id") REFERENCES "product_units"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_count_fkey" FOREIGN KEY ("business_id","count_id") REFERENCES "stock_counts"("business_id","id");--> statement-breakpoint
ALTER TABLE "products" ADD CONSTRAINT "products_low_stock" CHECK ("low_stock_milli" is null or "low_stock_milli" >= 0);--> statement-breakpoint
-- Row-level security and grants (ADR 0003). Movements and counts are append-only:
-- no UPDATE or DELETE for the app. Balances are updated with each movement.
GRANT SELECT, INSERT ON stock_movements, stock_counts, stock_count_lines TO app_user;--> statement-breakpoint
GRANT SELECT, INSERT, UPDATE ON stock_balances TO app_user;--> statement-breakpoint
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['stock_movements', 'stock_counts', 'stock_count_lines', 'stock_balances'] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY tenant_isolation ON %I USING (business_id = app_business_id()) WITH CHECK (business_id = app_business_id())',
      t);
  END LOOP;
END $$;
