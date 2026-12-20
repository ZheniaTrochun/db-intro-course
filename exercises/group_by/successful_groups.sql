SELECT
    sg.group_name,
    COUNT(DISTINCT sga.student_id) AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group sg
JOIN student_group_assignment sga
    ON sga.group_id = sg.group_id
JOIN enrolment e
    ON e.student_id = sga.student_id
WHERE e.grade IS NOT NULL
GROUP BY
    sg.group_id,
    sg.group_name
HAVING AVG(e.grade) > 75
ORDER BY
    avg_grade DESC,
    sg.group_name ASC;