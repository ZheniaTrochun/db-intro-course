-- AlterTable
ALTER TABLE "book" ADD COLUMN     "description" TEXT;

-- AlterTable
ALTER TABLE "reader" ADD COLUMN     "is_active" BOOLEAN NOT NULL DEFAULT true;
