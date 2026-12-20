WITH RECURSIVE course_semesters AS (
    SELECT
        c.course_id,
        1 AS min_year
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite cp
        WHERE cp.course_id = c.course_id
    )

    UNION ALL

    SELECT
        cp.course_id,
        cs.min_year + 1
    FROM course_prerequisite cp
    JOIN course_semesters cs
        ON cs.course_id = cp.prerequisite_course_id
)
SELECT
    c.course_id,
   c.course_name,
    COALESCE(MAX(cs.min_year), 1) AS min_year
FROM course c
LEFT JOIN course_semesters cs
ON cs.course_id = c.course_id
GROUP BY c.course_id, c.course_name
ORDER BY min_year, c.course_name;