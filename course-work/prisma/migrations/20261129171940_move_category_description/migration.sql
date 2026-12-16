BEGIN;

LOCK TABLE "category", "category_details" IN SHARE ROW EXCLUSIVE MODE;

INSERT INTO "category_details" ("category_id", "description")
SELECT "category_id", "description"
FROM "category"
WHERE "description" IS NOT NULL
ON CONFLICT ("category_id") DO NOTHING;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM "category" AS c
        LEFT JOIN "category_details" AS d USING ("category_id")
        WHERE c."description" IS NOT NULL
          AND c."description" IS DISTINCT FROM d."description"
    ) THEN
        RAISE EXCEPTION 'Resolve differing category descriptions before migration';
    END IF;
END
$$;

ALTER TABLE "category" DROP COLUMN "description";

COMMIT;