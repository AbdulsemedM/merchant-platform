CREATE TABLE "payments" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"sale_id" uuid,
	"return_id" uuid,
	"method" text NOT NULL,
	"amount_santim" bigint NOT NULL,
	"tendered_santim" bigint,
	"reference" text,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"occurred_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "payments_method" CHECK ("method" in ('cash', 'telebirr', 'cbe_birr', 'bank', 'other')),
	CONSTRAINT "payments_for" CHECK (("sale_id" is null) <> ("return_id" is null)),
	CONSTRAINT "payments_direction" CHECK (case when "sale_id" is not null then "amount_santim" > 0 else "amount_santim" < 0 end),
	CONSTRAINT "payments_tendered" CHECK ("tendered_santim" is null or ("method" = 'cash' and "tendered_santim" >= "amount_santim"))
);
--> statement-breakpoint
CREATE TABLE "sale_lines" (
	"id" uuid PRIMARY KEY,
	"sale_id" uuid NOT NULL,
	"business_id" uuid NOT NULL,
	"position" integer NOT NULL,
	"product_id" uuid NOT NULL,
	"product_name" text NOT NULL,
	"product_unit_id" uuid NOT NULL,
	"unit_key" text,
	"unit_name" text,
	"factor_milli" bigint NOT NULL,
	"quantity_milli" bigint NOT NULL,
	"list_price_santim" bigint,
	"server_price_santim" bigint,
	"price_santim" bigint NOT NULL,
	"price_reason" text,
	"amount_santim" bigint NOT NULL,
	"discount_santim" bigint NOT NULL,
	"tax_rate_bp" integer NOT NULL,
	"tax_santim" bigint NOT NULL,
	"total_santim" bigint NOT NULL,
	CONSTRAINT "sale_lines_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "sale_lines_position_key" UNIQUE("sale_id","position"),
	CONSTRAINT "sale_lines_quantity" CHECK ("quantity_milli" > 0 and "factor_milli" > 0),
	CONSTRAINT "sale_lines_unit_named" CHECK (("unit_key" is null) <> ("unit_name" is null)),
	CONSTRAINT "sale_lines_amounts" CHECK ("price_santim" >= 0 and "discount_santim" between 0 and "amount_santim" and "tax_santim" >= 0 and "total_santim" >= "tax_santim"),
	CONSTRAINT "sale_lines_tax_rate" CHECK ("tax_rate_bp" between 0 and 10000)
);
--> statement-breakpoint
CREATE TABLE "sale_return_lines" (
	"id" uuid PRIMARY KEY,
	"return_id" uuid NOT NULL,
	"business_id" uuid NOT NULL,
	"sale_line_id" uuid NOT NULL,
	"quantity_milli" bigint NOT NULL,
	"restock" boolean NOT NULL,
	"tax_santim" bigint NOT NULL,
	"total_santim" bigint NOT NULL,
	CONSTRAINT "sale_return_lines_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "sale_return_lines_once_key" UNIQUE("return_id","sale_line_id"),
	CONSTRAINT "sale_return_lines_amounts" CHECK ("quantity_milli" > 0 and "tax_santim" >= 0 and "total_santim" >= "tax_santim")
);
--> statement-breakpoint
CREATE TABLE "sale_returns" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"sale_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"number" text NOT NULL,
	"counter" bigint NOT NULL,
	"number_repeated" boolean DEFAULT false NOT NULL,
	"reason" text NOT NULL,
	"tax_santim" bigint NOT NULL,
	"total_santim" bigint NOT NULL,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"occurred_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "sale_returns_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "sale_returns_amounts" CHECK ("tax_santim" >= 0 and "total_santim" >= "tax_santim")
);
--> statement-breakpoint
CREATE TABLE "sales" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"number" text NOT NULL,
	"counter" bigint NOT NULL,
	"number_repeated" boolean DEFAULT false NOT NULL,
	"price_level_id" uuid NOT NULL,
	"discount_santim" bigint NOT NULL,
	"discount_reason" text,
	"tax_name" text,
	"tax_included" boolean NOT NULL,
	"tax_santim" bigint NOT NULL,
	"total_santim" bigint NOT NULL,
	"note" text,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"occurred_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "sales_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "sales_amounts" CHECK ("discount_santim" >= 0 and "tax_santim" >= 0 and "total_santim" >= "tax_santim")
);
--> statement-breakpoint
ALTER TABLE "stock_movements" ADD COLUMN "sale_line_id" uuid;--> statement-breakpoint
ALTER TABLE "stock_movements" ADD COLUMN "return_line_id" uuid;--> statement-breakpoint
CREATE INDEX "payments_sale_idx" ON "payments" ("sale_id");--> statement-breakpoint
CREATE INDEX "payments_return_idx" ON "payments" ("return_id");--> statement-breakpoint
CREATE INDEX "payments_location_idx" ON "payments" ("location_id","occurred_at");--> statement-breakpoint
CREATE INDEX "sale_return_lines_sale_line_idx" ON "sale_return_lines" ("sale_line_id");--> statement-breakpoint
CREATE INDEX "sale_returns_sale_idx" ON "sale_returns" ("sale_id");--> statement-breakpoint
CREATE INDEX "sale_returns_number_idx" ON "sale_returns" ("business_id","number");--> statement-breakpoint
CREATE INDEX "sale_returns_counter_idx" ON "sale_returns" ("business_id","device_id","counter");--> statement-breakpoint
CREATE INDEX "sales_location_idx" ON "sales" ("location_id","occurred_at","id");--> statement-breakpoint
CREATE INDEX "sales_number_idx" ON "sales" ("business_id","number");--> statement-breakpoint
CREATE INDEX "sales_counter_idx" ON "sales" ("business_id","device_id","counter");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_sale_line_fkey" FOREIGN KEY ("business_id","sale_line_id") REFERENCES "sale_lines"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_return_line_fkey" FOREIGN KEY ("business_id","return_line_id") REFERENCES "sale_return_lines"("business_id","id");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_sale_fkey" FOREIGN KEY ("business_id","sale_id") REFERENCES "sales"("business_id","id");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_return_fkey" FOREIGN KEY ("business_id","return_id") REFERENCES "sale_returns"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_lines" ADD CONSTRAINT "sale_lines_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "sale_lines" ADD CONSTRAINT "sale_lines_sale_fkey" FOREIGN KEY ("business_id","sale_id") REFERENCES "sales"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_lines" ADD CONSTRAINT "sale_lines_product_fkey" FOREIGN KEY ("business_id","product_id") REFERENCES "products"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_lines" ADD CONSTRAINT "sale_lines_unit_fkey" FOREIGN KEY ("business_id","product_unit_id") REFERENCES "product_units"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_return_lines" ADD CONSTRAINT "sale_return_lines_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "sale_return_lines" ADD CONSTRAINT "sale_return_lines_return_fkey" FOREIGN KEY ("business_id","return_id") REFERENCES "sale_returns"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_return_lines" ADD CONSTRAINT "sale_return_lines_sale_line_fkey" FOREIGN KEY ("business_id","sale_line_id") REFERENCES "sale_lines"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_returns" ADD CONSTRAINT "sale_returns_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "sale_returns" ADD CONSTRAINT "sale_returns_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "sale_returns" ADD CONSTRAINT "sale_returns_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "sale_returns" ADD CONSTRAINT "sale_returns_sale_fkey" FOREIGN KEY ("business_id","sale_id") REFERENCES "sales"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_returns" ADD CONSTRAINT "sale_returns_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_price_level_fkey" FOREIGN KEY ("business_id","price_level_id") REFERENCES "price_levels"("business_id","id");--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_sale" CHECK (("kind" = 'sale') = ("sale_line_id" is not null));--> statement-breakpoint
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_return" CHECK (("kind" = 'return') = ("return_line_id" is not null));--> statement-breakpoint
ALTER TABLE "stock_movements" DROP CONSTRAINT "stock_movements_kind", ADD CONSTRAINT "stock_movements_kind" CHECK ("kind" in ('opening', 'adjustment', 'count', 'sale', 'return'));--> statement-breakpoint
-- Row-level security and grants (ADR 0003). Append-only: no UPDATE or DELETE for the app.
GRANT SELECT, INSERT ON sales, sale_lines, sale_returns, sale_return_lines, payments TO app_user;--> statement-breakpoint
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['sales', 'sale_lines', 'sale_returns', 'sale_return_lines', 'payments'] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY tenant_isolation ON %I USING (business_id = app_business_id()) WITH CHECK (business_id = app_business_id())',
      t);
  END LOOP;
END $$;
