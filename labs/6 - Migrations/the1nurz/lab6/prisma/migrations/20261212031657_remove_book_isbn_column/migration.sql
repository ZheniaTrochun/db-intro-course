BEGIN;

-- Freeze the legacy values while they are copied and the column is removed.
LOCK TABLE "book" IN ACCESS EXCLUSIVE MODE;

INSERT INTO "book_isbn" ("book_id", "isbn")
SELECT "book_id", "isbn" FROM "book"
WHERE "isbn" IS NOT NULL
ON CONFLICT ("book_id", "isbn") DO NOTHING;

ALTER TABLE "book" DROP COLUMN "isbn";

COMMIT;
