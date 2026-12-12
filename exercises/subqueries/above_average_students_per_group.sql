-- Завдання:
--      Знайти студентів, чий середній бал перевищує середній бал їхньої групи
--      Використати два CTE: один для середнього балу студента, інший для середнього балу групи
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - назва групи (group_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - середній бал групи (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - назвою групи, потім за середнім балом студента (спадання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:

WITH student_grades AS (
    SELECT student_id, ROUND(AVG(grade), 2) AS avg_student_grade
    FROM enrolment
    GROUP BY student_id
), group_grades AS (
    SELECT a.group_id, ROUND(AVG(e.grade), 2) AS avg_group_grade
    FROM student_group_assignment AS a
    JOIN enrolment AS e ON e.student_id = a.student_id
    GROUP BY a.group_id
)
SELECT s.student_id, p.first_name || ' ' || p.last_name AS full_name, g.group_name, sg.avg_student_grade, gg.avg_group_grade
FROM student_grades AS sg
JOIN student AS s ON s.student_id = sg.student_id
JOIN student_group_assignment AS a ON s.student_id = a.student_id
JOIN group_grades AS gg ON a.group_id = gg.group_id
JOIN person AS p ON p.person_id = s.person_id
JOIN student_group AS g ON gg.group_id = g.group_id
WHERE sg.avg_student_grade > gg.avg_group_grade
ORDER BY g.group_name ASC, avg_student_grade DESC, full_name ASC;
