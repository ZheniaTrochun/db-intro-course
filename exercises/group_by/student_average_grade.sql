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
WITH student_avg AS (
    SELECT s.student_id AS student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        a.group_id AS group_id,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    JOIN student_group_assignment a ON a.student_id = s.student_id
    LEFT JOIN enrolment e ON e.student_id = s.student_id
        AND e.grade IS NOT NULL
    GROUP BY s.student_id, p.first_name, p.last_name, a.group_id
),
group_avg AS (
    SELECT sa.group_id AS group_id,
        AVG(sa.avg_student_grade) AS avg_group_grade
    FROM student_avg sa
    GROUP BY sa.group_id
)
SELECT sa.student_id AS student_id,
    sa.full_name AS full_name,
    ROUND(sa.avg_student_grade, 2) AS avg_student_grade,
    g.group_name AS group_name,
    ROUND(ga.avg_group_grade, 2) AS avg_group_grade
FROM student_avg sa
JOIN group_avg ga ON ga.group_id = sa.group_id
JOIN student_group g ON g.group_id = sa.group_id
ORDER BY g.group_name, sa.full_name, sa.student_id;