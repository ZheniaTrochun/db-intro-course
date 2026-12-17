BEGIN;

LOCK TABLE assessments, enrollments, students IN SHARE MODE;
LOCK TABLE grades IN ACCESS EXCLUSIVE MODE;

DO $$
DECLARE
    mismatches bigint;
BEGIN
    SELECT count(*) INTO mismatches
    FROM grades AS g
    JOIN enrollments AS e ON e.id = g.enrollment_id
    JOIN students AS s ON s.id = e.student_id
    JOIN assessments AS a ON a.id = g.assessment_id
    WHERE g.student_name IS DISTINCT FROM s.full_name
       OR g.assessment_title IS DISTINCT FROM a.title;

    IF mismatches > 0 THEN
        RAISE EXCEPTION 'Copied grade attributes differ in % row(s)', mismatches;
    END IF;

    RAISE NOTICE 'Copied grade attributes: % mismatches', mismatches;
END;
$$;

ALTER TABLE grades
    DROP COLUMN student_name,
    DROP COLUMN assessment_title;

COMMIT;
