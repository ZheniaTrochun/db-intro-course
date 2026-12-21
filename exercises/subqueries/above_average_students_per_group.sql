-- Завдання:
--      Знайти студентів, чий середній бал перевищує середній бал їхньої групи
--      Використати два CTE: один для середнього балу студента, інший для середнього балу групи
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - назва групи (group_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - середній бал групи (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - назвою групи, потім за середнім балом студента (спадання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:

WITH student_averages AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sg.group_name,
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
        p.first_name,
        p.last_name,
        sg.group_name
),
group_averages AS (
    SELECT
        sg.group_name,
        AVG(e.grade) AS avg_group_grade
    FROM student_group sg
    JOIN student_group_assignment sga
        ON sga.group_id = sg.group_id
    JOIN enrolment e
        ON e.student_id = sga.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sg.group_name
)
SELECT
    sa.student_id,
    sa.full_name,
    sa.group_name,
    ROUND(sa.avg_student_grade, 2) AS avg_student_grade,
    ROUND(ga.avg_group_grade, 2) AS avg_group_grade
FROM student_averages sa
JOIN group_averages ga
    ON ga.group_name = sa.group_name
WHERE ROUND(sa.avg_student_grade, 2) > ROUND(ga.avg_group_grade, 2)
ORDER BY
    sa.group_name ASC,
    sa.avg_student_grade DESC,
    sa.full_name ASC,
    sa.student_id ASC;