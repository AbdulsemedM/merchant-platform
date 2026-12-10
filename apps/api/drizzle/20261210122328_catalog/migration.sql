CREATE TABLE "price_levels" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"level_key" text,
	"name" text,
	"sort" integer DEFAULT 0 NOT NULL,
	"archived_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "price_levels_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "price_levels_key_or_name" CHECK (("level_key" is null) <> ("name" is null))
);
--> statement-breakpoint
CREATE TABLE "product_categories" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"name" text NOT NULL,
	"sort" integer DEFAULT 0 NOT NULL,
	"archived_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "product_categories_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "product_categories_name_present" CHECK (length(btrim("name")) > 0)
);
--> statement-breakpoint
CREATE TABLE "product_prices" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"product_unit_id" uuid NOT NULL,
	"price_level_id" uuid NOT NULL,
	"location_id" uuid,
	"price_santim" bigint,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "product_prices_scope_key" UNIQUE NULLS NOT DISTINCT("product_unit_id","price_level_id","location_id"),
	CONSTRAINT "product_prices_not_negative" CHECK ("price_santim" >= 0)
);
--> statement-breakpoint
CREATE TABLE "product_units" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"product_id" uuid NOT NULL,
	"unit_key" text,
	"name" text,
	"factor_milli" bigint NOT NULL,
	"is_base" boolean DEFAULT false NOT NULL,
	"sort" integer DEFAULT 0 NOT NULL,
	"archived_at" timestamp with time zone,
	CONSTRAINT "product_units_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "product_units_key_or_name" CHECK (("unit_key" is null) <> ("name" is null)),
	CONSTRAINT "product_units_factor_positive" CHECK ("factor_milli" >= 1),
	CONSTRAINT "product_units_base_factor" CHECK (not "is_base" or ("factor_milli" = 1000 and "archived_at" is null))
);
--> statement-breakpoint
CREATE TABLE "products" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"name" text NOT NULL,
	"category_id" uuid,
	"code" text,
	"tax_exempt" boolean DEFAULT false NOT NULL,
	"archived_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"version" integer DEFAULT 1 NOT NULL,
	CONSTRAINT "products_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "products_name_present" CHECK (length(btrim("name")) > 0),
	CONSTRAINT "products_code_format" CHECK ("code" ~ '^[A-Z0-9-]{1,20}$')
);
--> statement-breakpoint
ALTER TABLE "businesses" ADD COLUMN "prices_per_location" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "businesses" ADD COLUMN "tax_name" text;--> statement-breakpoint
ALTER TABLE "businesses" ADD COLUMN "tax_rate_bp" integer;--> statement-breakpoint
ALTER TABLE "businesses" ADD COLUMN "tax_included" boolean DEFAULT true NOT NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "product_units_one_base_key" ON "product_units" ("product_id") WHERE "is_base";--> statement-breakpoint
CREATE UNIQUE INDEX "products_business_code_key" ON "products" ("business_id","code") WHERE "code" is not null and "archived_at" is null;--> statement-breakpoint
ALTER TABLE "price_levels" ADD CONSTRAINT "price_levels_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "product_categories" ADD CONSTRAINT "product_categories_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "product_prices" ADD CONSTRAINT "product_prices_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "product_prices" ADD CONSTRAINT "product_prices_unit_fkey" FOREIGN KEY ("business_id","product_unit_id") REFERENCES "product_units"("business_id","id");--> statement-breakpoint
ALTER TABLE "product_prices" ADD CONSTRAINT "product_prices_level_fkey" FOREIGN KEY ("business_id","price_level_id") REFERENCES "price_levels"("business_id","id");--> statement-breakpoint
ALTER TABLE "product_prices" ADD CONSTRAINT "product_prices_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "product_units" ADD CONSTRAINT "product_units_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "product_units" ADD CONSTRAINT "product_units_product_fkey" FOREIGN KEY ("business_id","product_id") REFERENCES "products"("business_id","id");--> statement-breakpoint
ALTER TABLE "products" ADD CONSTRAINT "products_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "products" ADD CONSTRAINT "products_category_fkey" FOREIGN KEY ("business_id","category_id") REFERENCES "product_categories"("business_id","id");--> statement-breakpoint
ALTER TABLE "businesses" ADD CONSTRAINT "businesses_tax_complete" CHECK (("tax_name" is null) = ("tax_rate_bp" is null));--> statement-breakpoint
ALTER TABLE "businesses" ADD CONSTRAINT "businesses_tax_rate_range" CHECK ("tax_rate_bp" BETWEEN 0 AND 10000);--> statement-breakpoint
-- Row-level security and grants (ADR 0003). Catalog rows are archived, never deleted.
GRANT SELECT, INSERT, UPDATE ON product_categories, products, product_units, price_levels, product_prices TO app_user;--> statement-breakpoint
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['product_categories', 'products', 'product_units', 'price_levels', 'product_prices'] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY tenant_isolation ON %I USING (business_id = app_business_id()) WITH CHECK (business_id = app_business_id())',
      t);
  END LOOP;
END $$;--> statement-breakpoint
-- Every business starts with Retail and Wholesale (slice 3 spec §4.4); existing ones get them here,
-- with feed rows so phones pull them. `data` matches toPriceLevelResponse.
INSERT INTO price_levels (id, business_id, level_key, sort)
SELECT gen_random_uuid(), b.id, l.level_key, l.sort
FROM businesses b CROSS JOIN (VALUES ('retail', 0), ('wholesale', 1)) AS l(level_key, sort);--> statement-breakpoint
INSERT INTO change_feed (business_id, seq, entity, entity_id, op, data, version, location_id)
SELECT p.business_id,
  b.feed_seq + row_number() OVER (PARTITION BY p.business_id ORDER BY p.sort),
  'price-levels', p.id, 'upsert',
  jsonb_build_object('id', p.id, 'key', p.level_key, 'name', p.name, 'sort', p.sort, 'archived', false, 'version', p.version),
  p.version, NULL
FROM price_levels p JOIN businesses b ON b.id = p.business_id;--> statement-breakpoint
UPDATE businesses b SET feed_seq = coalesce((SELECT max(f.seq) FROM change_feed f WHERE f.business_id = b.id), 0);
