-- Завдання:
--      Для кожного студента знайти його середній бал у порівнянні з середнім балом по групі
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - назва групи (group_name)
--          - середній бал по групі (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - за назвою групи, потім за іменем студента, потім за ідентифікатором студента

-- Рішення:

WITH student_grades AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p
        ON s.person_id = p.person_id
    LEFT JOIN enrolment e
        ON s.student_id = e.student_id
    GROUP BY
        s.student_id,
        p.first_name,
        p.last_name
),
group_grades AS (
    SELECT
        sga.group_id,
        AVG(sg.avg_student_grade) AS avg_group_grade
    FROM student_group_assignment sga
    JOIN student_grades sg
        ON sga.student_id = sg.student_id
    GROUP BY sga.group_id
)
SELECT
    sg.student_id AS student_id,
    sg.full_name AS full_name,
    ROUND(sg.avg_student_grade, 2) AS avg_student_grade,
    g.group_name AS group_name,
    ROUND(gg.avg_group_grade, 2) AS avg_group_grade
FROM student_group_assignment sga
JOIN student_grades sg
    ON sga.student_id = sg.student_id
JOIN student_group g
    ON sga.group_id = g.group_id
LEFT JOIN group_grades gg
    ON sga.group_id = gg.group_id
ORDER BY
    g.group_name ASC,
    sg.full_name ASC,
    sg.student_id ASC;
