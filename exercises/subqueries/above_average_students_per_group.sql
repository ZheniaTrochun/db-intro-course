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
WITH student_grades AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sg.group_id,
        sg.group_name,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p ON s.person_id = p.person_id
    JOIN student_group_assignment sga ON s.student_id = sga.student_id
    JOIN student_group sg ON sga.group_id = sg.group_id
    JOIN enrolment e ON s.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY
        s.student_id,
        p.first_name,
        p.last_name,
        sg.group_id,
        sg.group_name
),
group_grades AS (
    SELECT
        sg.group_id,
        AVG(e.grade) AS avg_group_grade
    FROM student_group sg
    JOIN student_group_assignment sga ON sg.group_id = sga.group_id
    JOIN enrolment e ON sga.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sg.group_id
)
SELECT
    sg.student_id,
    sg.full_name,
    sg.group_name,
    ROUND(sg.avg_student_grade, 2) AS avg_student_grade,
    ROUND(gg.avg_group_grade, 2) AS avg_group_grade
FROM student_grades sg
JOIN group_grades gg ON sg.group_id = gg.group_id
WHERE sg.avg_student_grade > gg.avg_group_grade
ORDER BY
    sg.group_name,
    sg.avg_student_grade DESC,
    sg.full_name,
    sg.student_id;