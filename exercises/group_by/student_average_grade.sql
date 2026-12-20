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
        AVG(e.grade) AS avg_student_grade,
        g.group_id,
        g.group_name
    FROM student s
    JOIN person p ON s.person_id = p.person_id
    JOIN student_group_assignment a ON s.student_id = a.student_id
    JOIN student_group g ON a.group_id = g.group_id
    LEFT JOIN enrolment e ON s.student_id = e.student_id
    GROUP BY s.student_id, p.first_name, p.last_name,
             g.group_id, g.group_name
)
SELECT
    student_id,
    full_name,
    ROUND(avg_student_grade, 2) AS avg_student_grade,
    group_name,
    ROUND(AVG(avg_student_grade) OVER (PARTITION BY group_id), 2)
        AS avg_group_grade
FROM student_grades
ORDER BY group_name, full_name, student_id;
