-- This is an empty migration.
ALTER TABLE "review"
ADD CHECK (rating >= 0 AND rating <= 100);