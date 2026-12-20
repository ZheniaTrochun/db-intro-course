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
WITH group_grades AS (
    SELECT
        a.group_id,
        AVG(e.grade) AS avg_grade
    FROM student_group_assignment a
    JOIN enrolment e ON a.student_id = e.student_id
    GROUP BY a.group_id
)
SELECT
    s.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    ROUND(AVG(e.grade), 2) AS avg_student_grade,
    g.group_name,
    ROUND(gg.avg_grade, 2) AS avg_group_grade
FROM student s
JOIN person p ON s.person_id = p.person_id
JOIN student_group_assignment a ON s.student_id = a.student_id
JOIN student_group g ON a.group_id = g.group_id
LEFT JOIN enrolment e ON s.student_id = e.student_id
LEFT JOIN group_grades gg ON g.group_id = gg.group_id
GROUP BY s.student_id, p.first_name, p.last_name,
         g.group_id, g.group_name, gg.avg_grade
ORDER BY group_name, full_name, student_id;
