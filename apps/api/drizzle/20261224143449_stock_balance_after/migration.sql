DROP INDEX "stock_movements_history_idx";--> statement-breakpoint
ALTER TABLE "stock_movements" ADD COLUMN "balance_milli" bigint;--> statement-breakpoint
-- Movements recorded before this migration: the running sum, in the order the balance changed.
UPDATE "stock_movements" m SET "balance_milli" = r.balance FROM (
	SELECT id, sum(quantity_milli) OVER (PARTITION BY location_id, product_id ORDER BY balance_version) AS balance FROM "stock_movements"
) r WHERE r.id = m.id;--> statement-breakpoint
ALTER TABLE "stock_movements" ALTER COLUMN "balance_milli" SET NOT NULL;--> statement-breakpoint
CREATE UNIQUE INDEX "stock_movements_version_key" ON "stock_movements" ("location_id","product_id","balance_version");