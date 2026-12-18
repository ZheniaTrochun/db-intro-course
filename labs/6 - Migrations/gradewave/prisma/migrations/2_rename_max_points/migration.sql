BEGIN;

ALTER TABLE assessments RENAME COLUMN max_score TO max_points;

COMMIT;
