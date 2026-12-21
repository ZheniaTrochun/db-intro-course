SELECT
    c.course_name AS course_name,
    prerequisite.course_name AS prerequisite_name
FROM course c
LEFT JOIN course_prerequisite cp
    ON cp.course_id = c.course_id
LEFT JOIN course prerequisite
    ON prerequisite.course_id = cp.prerequisite_course_id
ORDER BY
    c.course_name,
    prerequisite.course_name;