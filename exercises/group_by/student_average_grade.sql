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
    SELECT s.student_id, s.person_id, ga.group_id, AVG(e.grade) AS average_grade
    FROM student s
    JOIN student_group_assignment ga ON ga.student_id = s.student_id
    LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, s.person_id, ga.group_id
)
SELECT sa.student_id, p.first_name || ' ' || p.last_name AS full_name,
       ROUND(sa.average_grade, 2) AS avg_student_grade, sg.group_name,
       ROUND(AVG(sa.average_grade) OVER (PARTITION BY sa.group_id), 2) AS avg_group_grade
FROM student_averages sa
JOIN person p ON p.person_id = sa.person_id
JOIN student_group sg ON sg.group_id = sa.group_id
ORDER BY sg.group_name, full_name, sa.student_id;
