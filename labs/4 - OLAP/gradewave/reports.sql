SELECT count(*) AS grade_count,
       sum(points) AS total_points,
       round(avg(points), 2) AS average_points,
       min(points) AS min_points,
       max(points) AS max_points
FROM grades;

SELECT o.id AS offering_id, c.title AS course_title, gr.code AS group_code,
       count(*) AS grade_count,
       round(avg(100.0 * g.points / a.max_score), 2) AS average_percent
FROM course_offerings AS o
JOIN courses AS c ON c.id = o.course_id
JOIN groups AS gr ON gr.id = o.group_id
JOIN assessments AS a ON a.offering_id = o.id
JOIN grades AS g ON g.assessment_id = a.id
JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = o.id
WHERE o.academic_year = 2026 AND o.term = 1
GROUP BY o.id, c.title, gr.code
HAVING count(*) >= 1
ORDER BY gr.code, c.title, o.id;

WITH counts AS (
    SELECT gr.id AS group_id, gr.code AS group_code, count(*) AS grade_count,
           count(*) FILTER (WHERE 100 * g.points >= 60 * a.max_score) AS passing_count
    FROM course_offerings AS o
    JOIN groups AS gr ON gr.id = o.group_id
    JOIN assessments AS a ON a.offering_id = o.id
    JOIN grades AS g ON g.assessment_id = a.id
    JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 1
    GROUP BY gr.id, gr.code
)
SELECT group_id, group_code, grade_count, passing_count,
       round(100.0 * passing_count / grade_count, 2) AS passing_percent
FROM counts
ORDER BY group_code, group_id;

WITH ranges AS (
    SELECT 1 AS bucket, '[0; 60)'::text AS label
    UNION ALL SELECT 2, '[60; 90)'
    UNION ALL SELECT 3, '[90; 100]'
), counts AS (
    SELECT CASE WHEN 100 * g.points < 60 * a.max_score THEN 1
                WHEN 100 * g.points < 90 * a.max_score THEN 2
                ELSE 3 END AS bucket,
           count(*) AS grade_count
    FROM course_offerings AS o
    JOIN assessments AS a ON a.offering_id = o.id
    JOIN grades AS g ON g.assessment_id = a.id
    JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 1
    GROUP BY 1
)
SELECT ranges.label AS range, coalesce(counts.grade_count, 0) AS grade_count
FROM ranges
LEFT JOIN counts USING (bucket)
ORDER BY ranges.bucket;

SELECT s.id AS student_id, s.full_name, o.id AS offering_id, c.title AS course_title,
       gr.code AS group_code, count(*) AS missing_count
FROM course_offerings AS o
JOIN courses AS c ON c.id = o.course_id
JOIN groups AS gr ON gr.id = o.group_id
JOIN enrollments AS e ON e.offering_id = o.id
JOIN students AS s ON s.id = e.student_id
JOIN assessments AS a ON a.offering_id = o.id AND a.status = 'open'
LEFT JOIN grades AS g ON g.assessment_id = a.id AND g.enrollment_id = e.id
WHERE o.academic_year = 2026 AND o.term = 1 AND g.enrollment_id IS NULL
GROUP BY s.id, o.id, c.title, gr.code
ORDER BY gr.code, c.title, s.full_name, o.id, s.id;

SELECT s.full_name, c.title AS course_title, a.title AS assessment_title, g.points
FROM grades AS g
INNER JOIN assessments AS a ON a.id = g.assessment_id
INNER JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = a.offering_id
INNER JOIN students AS s ON s.id = e.student_id
INNER JOIN course_offerings AS o ON o.id = a.offering_id
INNER JOIN courses AS c ON c.id = o.course_id
WHERE o.academic_year = 2026
ORDER BY o.term, o.id, a.id, e.id;

SELECT c.title AS course_title, a.title AS assessment_title, a.max_score, g.points
FROM enrollments AS e
JOIN course_offerings AS o ON o.id = e.offering_id
JOIN courses AS c ON c.id = o.course_id
JOIN assessments AS a ON a.offering_id = o.id AND a.status = 'open'
LEFT JOIN grades AS g ON g.assessment_id = a.id AND g.enrollment_id = e.id
WHERE e.student_id = 2 AND o.academic_year = 2026 AND o.term = 1
ORDER BY c.title, a.title, a.id;

WITH first_term AS (
    SELECT o.group_id, count(*) AS enrollment_count
    FROM course_offerings AS o
    JOIN enrollments AS e ON e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 1
    GROUP BY o.group_id
), second_term AS (
    SELECT o.group_id, count(*) AS enrollment_count
    FROM course_offerings AS o
    JOIN enrollments AS e ON e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 2
    GROUP BY o.group_id
)
SELECT gr.code AS group_code, coalesce(f.enrollment_count, 0) AS first_term,
       coalesce(s.enrollment_count, 0) AS second_term
FROM first_term AS f
FULL OUTER JOIN second_term AS s USING (group_id)
JOIN groups AS gr ON gr.id = coalesce(f.group_id, s.group_id)
ORDER BY gr.code;

SELECT s.id, s.full_name
FROM students AS s
WHERE EXISTS (
    SELECT 1
    FROM enrollments AS e
    JOIN course_offerings AS o ON o.id = e.offering_id
    JOIN grades AS g ON g.enrollment_id = e.id
    JOIN assessments AS a ON a.id = g.assessment_id AND a.offering_id = o.id
    WHERE e.student_id = s.id AND o.academic_year = 2026 AND o.term = 1
      AND 100 * g.points < 60 * a.max_score
)
ORDER BY s.id;

SELECT a.id, a.title, o.term
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE o.academic_year = 2026 AND a.status = 'open'
  AND NOT EXISTS (
    SELECT 1
    FROM grades AS g
    JOIN enrollments AS e ON e.id = g.enrollment_id
    WHERE g.assessment_id = a.id AND e.offering_id = a.offering_id
)
ORDER BY o.term, a.id;

SELECT s.full_name, a.title AS assessment_title, g.points, a.max_score,
       round(100.0 * g.points / a.max_score, 2) AS grade_percent
FROM grades AS g
JOIN assessments AS a ON a.id = g.assessment_id
JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = a.offering_id
JOIN students AS s ON s.id = e.student_id
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE o.academic_year = 2026 AND o.term = 1
  AND g.points > (
    SELECT avg(other.points)
    FROM grades AS other
    JOIN enrollments AS other_enrollment ON other_enrollment.id = other.enrollment_id
    WHERE other.assessment_id = a.id AND other_enrollment.offering_id = a.offering_id
)
ORDER BY a.id, s.id;
