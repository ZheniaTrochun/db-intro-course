BEGIN;
ALTER TABLE "edition" ADD COLUMN "publisher_id" INTEGER;
CREATE TABLE "publisher" (
    "publisher_id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,

    CONSTRAINT "publisher_pkey" PRIMARY KEY ("publisher_id")
);
CREATE UNIQUE INDEX "publisher_name_key" ON "publisher"("name");

ALTER TABLE publisher ADD CONSTRAINT publisher_name_not_blank CHECK (btrim(name) <> ''),
 ADD CONSTRAINT publisher_positive_id CHECK (publisher_id > 0);
INSERT INTO publisher(name)
SELECT DISTINCT publisher_name FROM edition WHERE publisher_name IS NOT NULL ORDER BY publisher_name;
UPDATE edition e SET publisher_id=p.publisher_id FROM publisher p WHERE p.name=e.publisher_name;
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM edition e LEFT JOIN publisher p USING(publisher_id)
            WHERE e.publisher_name IS DISTINCT FROM p.name) THEN
  RAISE EXCEPTION 'Publisher migration would lose data';
 END IF;
END $$;
SET CONSTRAINTS ALL IMMEDIATE;
ALTER TABLE "edition" ADD CONSTRAINT "edition_publisher_id_fkey" FOREIGN KEY ("publisher_id") REFERENCES "publisher"("publisher_id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE edition DROP COLUMN publisher_name;
COMMIT;
