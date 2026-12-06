-- AlterTable
ALTER TABLE "issue" ADD COLUMN     "book_series_id" INTEGER;

-- AddForeignKey
ALTER TABLE "issue" ADD CONSTRAINT "issue_book_series_id_fkey" FOREIGN KEY ("book_series_id") REFERENCES "book_series"("book_series_id") ON DELETE SET NULL ON UPDATE NO ACTION;
