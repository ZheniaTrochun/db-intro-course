SELECT
    c.course_name AS course_name,
    COUNT(DISTINCT e.student_id) AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM course c
JOIN enrolment e
    ON e.course_id = c.course_id
GROUP BY
    c.course_id,
    c.course_name
HAVING COUNT(DISTINCT e.student_id) > 100
ORDER BY
    student_count DESC,
    course_name ASC;