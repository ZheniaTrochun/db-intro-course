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
    SELECT sga.student_id, sga.group_id, AVG(e.grade) AS avg_grade
    FROM student_group_assignment AS sga
    LEFT JOIN enrolment AS e ON e.student_id = sga.student_id AND e.grade IS NOT NULL
    GROUP BY sga.student_id, sga.group_id
), group_grades AS (
    SELECT group_id, AVG(avg_grade) AS avg_grade
    FROM student_grades
    WHERE avg_grade IS NOT NULL
    GROUP BY group_id
)
SELECT s.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       ROUND(sg.avg_grade, 2) AS avg_student_grade,
       g.group_name,
       ROUND(gg.avg_grade, 2) AS avg_group_grade
FROM student_grades AS sg
JOIN student AS s ON s.student_id = sg.student_id
JOIN person AS p ON p.person_id = s.person_id
JOIN student_group AS g ON g.group_id = sg.group_id
LEFT JOIN group_grades AS gg ON gg.group_id = g.group_id
ORDER BY g.group_name, full_name, s.student_id;
