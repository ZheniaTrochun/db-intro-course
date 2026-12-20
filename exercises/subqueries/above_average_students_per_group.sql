WITH student_averages AS (
    SELECT
        s.student_id,
        sga.group_id,
        sg.group_name,
        p.first_name || ' ' || p.last_name AS full_name,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p
        ON p.person_id = s.person_id
    JOIN student_group_assignment sga
        ON sga.student_id = s.student_id
    JOIN student_group sg
        ON sg.group_id = sga.group_id
    JOIN enrolment e
        ON e.student_id = s.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY
        s.student_id,
        sga.group_id,
        sg.group_name,
        p.first_name,
        p.last_name
),
group_averages AS (
    SELECT
        sga.group_id,
        AVG(e.grade) AS avg_group_grade
    FROM student_group_assignment sga
    JOIN enrolment e
        ON e.student_id = sga.student_id
      AND e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
    sa.student_id,
    sa.full_name,
    sa.group_name,
    ROUND(sa.avg_student_grade, 2) AS avg_student_grade,
    ROUND(ga.avg_group_grade, 2) AS avg_group_grade
FROM student_averages sa
JOIN group_averages ga
    ON ga.group_id = sa.group_id
WHERE ROUND(sa.avg_student_grade, 2) > ROUND(ga.avg_group_grade, 2)
ORDER BY
    sa.group_name,
    sa.avg_student_grade DESC,
    sa.full_name,
    sa.student_id;
