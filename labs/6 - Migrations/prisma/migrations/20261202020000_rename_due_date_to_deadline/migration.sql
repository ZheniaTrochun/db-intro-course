-- AlterTable
ALTER TABLE "homeworks" DROP COLUMN "due_date";
ALTER TABLE "homeworks" ADD COLUMN "deadline" DATE;
