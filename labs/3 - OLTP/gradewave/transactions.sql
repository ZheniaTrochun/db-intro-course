SELECT count(*) FROM groups;
SELECT count(*) FROM students;
SELECT count(*) FROM teachers;
SELECT count(*) FROM courses;
SELECT count(*) FROM course_offerings;
SELECT count(*) FROM enrollments;
SELECT count(*) FROM assessments;
SELECT count(*) FROM grades;

SELECT o.id, o.academic_year, o.term, c.id AS course_id, c.title AS course_title
FROM enrollments AS e
JOIN course_offerings AS o ON o.id = e.offering_id
JOIN courses AS c ON c.id = o.course_id
WHERE e.student_id = 2 AND o.academic_year = 2026 AND o.term = 1
ORDER BY c.title, o.id
LIMIT 20 OFFSET 0;

BEGIN;

SELECT EXISTS (
    SELECT 1 FROM course_offerings WHERE id = 1 AND teacher_id = 1
);

INSERT INTO assessments (offering_id, title, max_score)
VALUES (1, 'Пробна робота', 20.00)
RETURNING id, offering_id, title, max_score::text AS max_score, status;

COMMIT;

SELECT id, offering_id, title, max_score, status
FROM assessments
WHERE id = 6;

BEGIN;

SELECT EXISTS (
    SELECT 1 FROM course_offerings WHERE id = 1 AND teacher_id = 1
);

INSERT INTO assessments (offering_id, title, max_score)
VALUES (1, 'Чернетка для відкату', 10.00)
RETURNING id, offering_id, title, max_score::text AS max_score, status;

ROLLBACK;

SELECT id, title
FROM assessments
WHERE id = 7;

BEGIN;

SELECT a.status
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE a.id = 1 AND o.teacher_id = 1
FOR UPDATE OF a;

SELECT (19.50 <= a.max_score)::boolean AS within_maximum
FROM assessments AS a
JOIN enrollments AS e ON e.offering_id = a.offering_id
WHERE a.id = 1 AND e.id = 1;

SELECT points, version
FROM grades
WHERE assessment_id = 1 AND enrollment_id = 1 AND version = 1;

UPDATE grades
SET points = 19.50,
    version = version + 1,
    updated_at = clock_timestamp()
WHERE assessment_id = 1 AND enrollment_id = 1 AND version = 1
RETURNING assessment_id, enrollment_id, points::text AS points, version, updated_at;

COMMIT;

SELECT points, version
FROM grades
WHERE assessment_id = 1 AND enrollment_id = 1;

BEGIN;

SELECT a.status
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE a.id = 1 AND o.teacher_id = 1
FOR UPDATE OF a;

SELECT (17.00 <= a.max_score)::boolean AS within_maximum
FROM assessments AS a
JOIN enrollments AS e ON e.offering_id = a.offering_id
WHERE a.id = 1 AND e.id = 1;

UPDATE grades
SET points = 17.00,
    version = version + 1,
    updated_at = clock_timestamp()
WHERE assessment_id = 1 AND enrollment_id = 1 AND version = 1
RETURNING assessment_id, enrollment_id, points::text AS points, version, updated_at;

SELECT EXISTS (
    SELECT 1 FROM grades WHERE assessment_id = 1 AND enrollment_id = 1
);

ROLLBACK;

SELECT points, version
FROM grades
WHERE assessment_id = 1 AND enrollment_id = 1;

BEGIN;

SELECT a.status
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE a.id = 6 AND o.teacher_id = 1
FOR UPDATE OF a;

DELETE FROM assessments WHERE id = 6;

COMMIT;

SELECT id, title
FROM assessments
WHERE id = 6;
