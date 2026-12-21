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

WITH student_averages AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sga.group_id,
        sg.group_name,
        AVG(e.grade) AS raw_student_grade,
        ROUND(AVG(e.grade), 2) AS avg_student_grade
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    JOIN student_group_assignment sga ON sga.student_id = s.student_id
    JOIN student_group sg ON sg.group_id = sga.group_id
    JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY
        s.student_id,
        p.first_name,
        p.last_name,
        sga.group_id,
        sg.group_name
),
group_averages AS (
    SELECT
        group_id,
        ROUND(AVG(raw_student_grade), 2) AS avg_group_grade
    FROM student_averages
    GROUP BY group_id
)
SELECT
    sa.student_id,
    sa.full_name,
    sa.avg_student_grade,
    sa.group_name,
    ga.avg_group_grade
FROM student_averages sa
JOIN group_averages ga ON ga.group_id = sa.group_id
ORDER BY
    sa.group_name,
    sa.full_name,
    sa.student_id;