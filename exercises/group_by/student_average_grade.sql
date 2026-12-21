WITH student_averages AS (
    SELECT
        s.student_id,
        sga.group_id,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN student_group_assignment sga
        ON sga.student_id = s.student_id
    LEFT JOIN enrolment e
        ON e.student_id = s.student_id
       AND e.grade IS NOT NULL
    GROUP BY
        s.student_id,
        sga.group_id
),
group_averages AS (
    SELECT
        group_id,
        ROUND(AVG(avg_student_grade), 2) AS avg_group_grade
    FROM student_averages
    GROUP BY group_id
)
SELECT
    sa.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    ROUND(sa.avg_student_grade, 2) AS avg_student_grade,
    sg.group_name,
    ga.avg_group_grade
FROM student_averages sa
JOIN student s
    ON s.student_id = sa.student_id
JOIN person p
    ON p.person_id = s.person_id
JOIN student_group sg
    ON sg.group_id = sa.group_id
LEFT JOIN group_averages ga
    ON ga.group_id = sa.group_id
ORDER BY
    sg.group_name,
    full_name,
    sa.student_id;