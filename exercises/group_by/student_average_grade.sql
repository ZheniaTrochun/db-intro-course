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
    SELECT s.student_id,
           p.first_name || ' ' || p.last_name AS full_name,
           AVG(e.grade)                       AS avg_grade
    FROM student s
             JOIN person p ON p.person_id = s.person_id
             LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, p.first_name, p.last_name
),
group_avg AS (
    SELECT sga.group_id,
           AVG(sa.avg_grade) AS avg_grade
    FROM student_group_assignment sga
             JOIN student_avg sa ON sa.student_id = sga.student_id
    GROUP BY sga.group_id
)
SELECT sa.student_id,
       sa.full_name,
       ROUND(sa.avg_grade, 2) AS avg_student_grade,
       sg.group_name,
       ROUND(ga.avg_grade, 2) AS avg_group_grade
FROM student_avg sa
         JOIN student_group_assignment sga ON sga.student_id = sa.student_id
         JOIN student_group sg ON sg.group_id = sga.group_id
         JOIN group_avg ga ON ga.group_id = sg.group_id
ORDER BY sg.group_name, sa.full_name, sa.student_id;
