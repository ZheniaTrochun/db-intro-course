BEGIN;
CREATE TABLE "edition_review" (
    "review_id" SERIAL NOT NULL,
    "reader_id" INTEGER NOT NULL,
    "edition_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "note" TEXT,

    CONSTRAINT "edition_review_pkey" PRIMARY KEY ("review_id")
);
CREATE INDEX "edition_review_edition_id_idx" ON "edition_review"("edition_id");
CREATE UNIQUE INDEX "edition_review_reader_id_edition_id_key" ON "edition_review"("reader_id", "edition_id");
ALTER TABLE "edition_review" ADD CONSTRAINT "edition_review_reader_id_fkey" FOREIGN KEY ("reader_id") REFERENCES "reader"("reader_id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "edition_review" ADD CONSTRAINT "edition_review_edition_id_fkey" FOREIGN KEY ("edition_id") REFERENCES "edition"("edition_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

ALTER TABLE edition_review ADD CONSTRAINT review_rating_range CHECK (rating BETWEEN 1 AND 5),
 ADD CONSTRAINT review_positive_id CHECK (review_id > 0),
 ADD CONSTRAINT review_note_not_blank CHECK (note IS NULL OR btrim(note) <> '');
COMMIT;
