CREATE TABLE "customer_balances" (
	"customer_id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"balance_santim" bigint NOT NULL,
	"version" integer NOT NULL,
	"last_paid_at" timestamp with time zone,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "customer_payments" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"customer_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"number" text NOT NULL,
	"counter" bigint NOT NULL,
	"number_repeated" boolean DEFAULT false NOT NULL,
	"total_santim" bigint NOT NULL,
	"note" text,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"occurred_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "customer_payments_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "customer_payments_total" CHECK ("total_santim" > 0)
);
--> statement-breakpoint
CREATE TABLE "customers" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"name" text NOT NULL,
	"phone" text,
	"note" text,
	"credit_limit_santim" bigint,
	"archived_at" timestamp with time zone,
	"version" integer DEFAULT 1 NOT NULL,
	"created_by" uuid NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "customers_business_id_key" UNIQUE("business_id","id"),
	CONSTRAINT "customers_credit_limit" CHECK ("credit_limit_santim" is null or "credit_limit_santim" >= 0)
);
--> statement-breakpoint
CREATE TABLE "customer_entries" (
	"id" uuid PRIMARY KEY,
	"business_id" uuid NOT NULL,
	"customer_id" uuid NOT NULL,
	"location_id" uuid NOT NULL,
	"kind" text NOT NULL,
	"reason" text,
	"amount_santim" bigint NOT NULL,
	"sale_id" uuid,
	"return_id" uuid,
	"payment_id" uuid,
	"note" text,
	"balance_santim" bigint NOT NULL,
	"balance_version" integer NOT NULL,
	"actor_user_id" uuid NOT NULL,
	"device_id" uuid,
	"occurred_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "customer_entries_kind" CHECK ("kind" in ('opening', 'sale', 'return', 'payment', 'payment_cancelled', 'correction')),
	CONSTRAINT "customer_entries_sign" CHECK (case "kind"
        when 'sale' then "amount_santim" >= 0
        when 'return' then "amount_santim" <= 0
        when 'payment' then "amount_santim" < 0
        when 'correction' then "amount_santim" <> 0
        else "amount_santim" > 0 end),
	CONSTRAINT "customer_entries_sale" CHECK (("kind" = 'sale') = ("sale_id" is not null)),
	CONSTRAINT "customer_entries_return" CHECK (("kind" = 'return') = ("return_id" is not null)),
	CONSTRAINT "customer_entries_payment" CHECK (("kind" in ('payment', 'payment_cancelled')) = ("payment_id" is not null)),
	CONSTRAINT "customer_entries_reason" CHECK (("kind" = 'correction') = ("reason" is not null))
);
--> statement-breakpoint
ALTER TABLE "payments" ADD COLUMN "customer_payment_id" uuid;--> statement-breakpoint
ALTER TABLE "sale_returns" ADD COLUMN "credit_santim" bigint DEFAULT 0 NOT NULL;--> statement-breakpoint
ALTER TABLE "sales" ADD COLUMN "customer_id" uuid;--> statement-breakpoint
ALTER TABLE "sales" ADD COLUMN "customer_name" text;--> statement-breakpoint
ALTER TABLE "sales" ADD COLUMN "credit_santim" bigint DEFAULT 0 NOT NULL;--> statement-breakpoint
CREATE INDEX "payments_customer_payment_idx" ON "payments" ("customer_payment_id");--> statement-breakpoint
CREATE INDEX "customer_payments_customer_idx" ON "customer_payments" ("customer_id","occurred_at");--> statement-breakpoint
CREATE INDEX "customer_payments_number_idx" ON "customer_payments" ("business_id","number");--> statement-breakpoint
CREATE INDEX "customer_payments_counter_idx" ON "customer_payments" ("business_id","device_id","counter");--> statement-breakpoint
CREATE UNIQUE INDEX "customer_entries_version_key" ON "customer_entries" ("customer_id","balance_version");--> statement-breakpoint
CREATE UNIQUE INDEX "customer_entries_opening_key" ON "customer_entries" ("customer_id") WHERE "kind" = 'opening';--> statement-breakpoint
CREATE UNIQUE INDEX "customer_entries_cancelled_key" ON "customer_entries" ("payment_id") WHERE "kind" = 'payment_cancelled';--> statement-breakpoint
CREATE INDEX "customer_entries_history_idx" ON "customer_entries" ("customer_id","occurred_at","balance_version");--> statement-breakpoint
ALTER TABLE "payments" ADD CONSTRAINT "payments_customer_payment_fkey" FOREIGN KEY ("business_id","customer_payment_id") REFERENCES "customer_payments"("business_id","id");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_customer_fkey" FOREIGN KEY ("business_id","customer_id") REFERENCES "customers"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_balances" ADD CONSTRAINT "customer_balances_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "customer_balances" ADD CONSTRAINT "customer_balances_customer_fkey" FOREIGN KEY ("business_id","customer_id") REFERENCES "customers"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_payments" ADD CONSTRAINT "customer_payments_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "customer_payments" ADD CONSTRAINT "customer_payments_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "customer_payments" ADD CONSTRAINT "customer_payments_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "customer_payments" ADD CONSTRAINT "customer_payments_customer_fkey" FOREIGN KEY ("business_id","customer_id") REFERENCES "customers"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_payments" ADD CONSTRAINT "customer_payments_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "customers" ADD CONSTRAINT "customers_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "customers" ADD CONSTRAINT "customers_created_by_users_id_fkey" FOREIGN KEY ("created_by") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_business_id_businesses_id_fkey" FOREIGN KEY ("business_id") REFERENCES "businesses"("id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_actor_user_id_users_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_device_id_devices_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_customer_fkey" FOREIGN KEY ("business_id","customer_id") REFERENCES "customers"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_location_fkey" FOREIGN KEY ("business_id","location_id") REFERENCES "locations"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_sale_fkey" FOREIGN KEY ("business_id","sale_id") REFERENCES "sales"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_return_fkey" FOREIGN KEY ("business_id","return_id") REFERENCES "sale_returns"("business_id","id");--> statement-breakpoint
ALTER TABLE "customer_entries" ADD CONSTRAINT "customer_entries_payment_fkey" FOREIGN KEY ("business_id","payment_id") REFERENCES "customer_payments"("business_id","id");--> statement-breakpoint
ALTER TABLE "sale_returns" ADD CONSTRAINT "sale_returns_credit" CHECK ("credit_santim" between 0 and "total_santim");--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_customer" CHECK (("customer_id" is null) = ("customer_name" is null));--> statement-breakpoint
ALTER TABLE "sales" ADD CONSTRAINT "sales_credit" CHECK ("credit_santim" between 0 and "total_santim" and ("credit_santim" = 0 or "customer_id" is not null));--> statement-breakpoint
ALTER TABLE "payments" DROP CONSTRAINT "payments_for", ADD CONSTRAINT "payments_for" CHECK (num_nonnulls("sale_id", "return_id", "customer_payment_id") = 1);--> statement-breakpoint
ALTER TABLE "payments" DROP CONSTRAINT "payments_direction", ADD CONSTRAINT "payments_direction" CHECK (case when "sale_id" is not null then "amount_santim" > 0 when "return_id" is not null then "amount_santim" < 0 else "amount_santim" <> 0 end);--> statement-breakpoint
-- Row-level security and grants (ADR 0003). Payments and entries are append-only: no UPDATE or DELETE for the app.
GRANT SELECT, INSERT ON customer_payments, customer_entries TO app_user;--> statement-breakpoint
GRANT SELECT, INSERT, UPDATE ON customers, customer_balances TO app_user;--> statement-breakpoint
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['customers', 'customer_balances', 'customer_payments', 'customer_entries'] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY tenant_isolation ON %I USING (business_id = app_business_id()) WITH CHECK (business_id = app_business_id())',
      t);
  END LOOP;
END $$;
