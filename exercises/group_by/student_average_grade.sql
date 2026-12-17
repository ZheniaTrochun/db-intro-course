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
    SELECT s.student_id,
           p.first_name || ' ' || p.last_name AS full_name,
           sg.group_id,
           sg.group_name,
           AVG(e.grade) AS avg_grade
    FROM student s
    JOIN person p ON s.person_id = p.person_id
    JOIN student_group_assignment sga ON s.student_id = sga.student_id
    JOIN student_group sg ON sga.group_id = sg.group_id
    LEFT JOIN enrolment e ON s.student_id = e.student_id
    GROUP BY s.student_id, p.first_name, p.last_name, sg.group_id, sg.group_name
),
group_grades AS (
    SELECT group_id, AVG(avg_grade) AS avg_group_grade
    FROM student_grades
    GROUP BY group_id
)
SELECT s.student_id,
       s.full_name,
       ROUND(s.avg_grade, 2) AS avg_student_grade,
       s.group_name,
       ROUND(g.avg_group_grade, 2) AS avg_group_grade
FROM student_grades s
JOIN group_grades g ON s.group_id = g.group_id
ORDER BY s.group_name, s.full_name, s.student_id;