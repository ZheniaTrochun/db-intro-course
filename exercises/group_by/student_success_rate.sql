SELECT
    sg.start_year,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group sg
JOIN student_group_assignment sga
    ON sga.group_id = sg.group_id
JOIN enrolment e
    ON e.student_id = sga.student_id
WHERE e.grade IS NOT NULL
GROUP BY sg.start_year
ORDER BY sg.start_year ASC;