BEGIN;

-- CreateTable
CREATE TABLE "book_isbn" (
    "book_id" INTEGER NOT NULL,
    "isbn" VARCHAR(13) NOT NULL,

    CONSTRAINT "book_isbn_pkey" PRIMARY KEY ("book_id","isbn")
);

-- AddForeignKey
ALTER TABLE "book_isbn" ADD CONSTRAINT "book_isbn_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "book"("book_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- Preserve the ISBN-10 / ISBN-13 format rule from Lab 5.
ALTER TABLE "book_isbn"
    ADD CONSTRAINT "book_isbn_isbn_check" CHECK ("isbn" ~ '^([0-9]{9}[0-9X]|[0-9]{13})$');

COMMIT;
