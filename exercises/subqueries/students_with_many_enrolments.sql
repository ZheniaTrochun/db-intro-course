WITH student_courses AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        COUNT(e.course_id) AS course_number
    FROM student s
    JOIN person p
        ON p.person_id = s.person_id
    LEFT JOIN enrolment e
        ON e.student_id = s.student_id
    GROUP BY
        s.student_id,
        p.first_name,
        p.last_name
)
SELECT
    student_id,
    full_name,
    course_number,
    ROUND((
        SELECT AVG(course_number::numeric)
        FROM student_courses
    ), 2)::double precision AS avg_number
FROM student_courses
WHERE course_number > (
    SELECT AVG(course_number)
    FROM student_courses
)
ORDER BY
    course_number DESC,
    full_name;
