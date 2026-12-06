-- CreateTable
CREATE TABLE "book_series" (
    "book_series_id" SERIAL NOT NULL,
    "book_series_name" VARCHAR(256) NOT NULL,
    "book_series_description" VARCHAR(2048),

    CONSTRAINT "book_series_pkey" PRIMARY KEY ("book_series_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "book_series_book_series_name_key" ON "book_series"("book_series_name");
