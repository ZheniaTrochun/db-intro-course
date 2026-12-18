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
WITH StudentAvgs AS (
    SELECT s.student_id, p.first_name || ' ' || p.last_name AS full_name, sg.group_id, sg.group_name,AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    LEFT JOIN enrolment e ON e.student_id = s.student_id
    JOIN student_group_assignment sga ON sga.student_id = s.student_id
    JOIN student_group sg ON sg.group_id = sga.group_id
    GROUP BY s.student_id, p.first_name, p.last_name, sg.group_id, sg.group_name
), GroupAvgs AS (
    SELECT group_id, AVG(avg_student_grade) AS avg_group_grade FROM StudentAvgs GROUP BY group_id
)
SELECT sa.student_id, sa.full_name, ROUND(sa.avg_student_grade, 2) AS avg_student_grade, sa.group_name, ROUND(ga.avg_group_grade, 2) AS avg_group_grade
FROM StudentAvgs sa
JOIN GroupAvgs ga ON ga.group_id = sa.group_id
ORDER BY sa.group_name, sa.full_name, sa.student_id;