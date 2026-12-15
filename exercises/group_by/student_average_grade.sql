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
        CONCAT(p.first_name, ' ', p.last_name) AS full_name,
        sg.group_id,
        sg.group_name,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p
        ON s.person_id = p.person_id
    JOIN student_group_assignment sga
        ON s.student_id = sga.student_id
    JOIN student_group sg
        ON sga.group_id = sg.group_id
    LEFT JOIN enrolment e
        ON s.student_id = e.student_id
    GROUP BY
        s.student_id,
        p.first_name,
        p.last_name,
        sg.group_id,
        sg.group_name
)
SELECT
    student_id,
    full_name,
    ROUND(avg_student_grade, 2) AS avg_student_grade,
    group_name,
    ROUND(
        AVG(avg_student_grade) OVER (PARTITION BY group_id),
        2
    ) AS avg_group_grade
FROM student_grades
ORDER BY
    group_name,
    full_name,
    student_id;
