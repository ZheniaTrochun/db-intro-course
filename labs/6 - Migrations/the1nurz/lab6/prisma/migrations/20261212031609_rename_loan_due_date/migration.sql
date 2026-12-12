BEGIN;

ALTER TABLE "loan" RENAME COLUMN "due_date" TO "planned_return_date";
ALTER TABLE "loan" RENAME CONSTRAINT "loan_due_date_check" TO "loan_planned_return_date_check";

COMMIT;
