BEGIN;

-- Move descriptions before removing the old column
INSERT INTO "product_details" ("product_id", "description")
SELECT "product_id", "description"
FROM "products";

-- Remove the old description column
ALTER TABLE "products"
DROP COLUMN "description";

COMMIT;