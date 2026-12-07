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
        sga.group_id,
        ROUND(AVG(e.grade), 2) AS avg_group_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON e.student_id = sga.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
    s.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    ROUND(AVG(e.grade), 2) AS avg_student_grade,
    g.group_name,
    ROUND(AVG(AVG(e.grade)) OVER (PARTITION BY g.group_id), 2) AS avg_group_grade
FROM student s
JOIN person p ON p.person_id = s.person_id
JOIN student_group_assignment sga ON sga.student_id = s.student_id
JOIN student_group g ON g.group_id = sga.group_id
LEFT JOIN enrolment e ON e.student_id = s.student_id AND e.grade IS NOT NULL
GROUP BY s.student_id, p.first_name, p.last_name, g.group_id, g.group_name
ORDER BY g.group_name, full_name, s.student_id;