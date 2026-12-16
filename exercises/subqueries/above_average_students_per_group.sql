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
WITH student_averages AS (
    SELECT s.student_id, s.person_id, ga.group_id, ROUND(AVG(e.grade), 2) AS average_grade
    FROM student s
    JOIN student_group_assignment ga ON ga.student_id = s.student_id
    JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, s.person_id, ga.group_id
), group_averages AS (
    SELECT ga.group_id, ROUND(AVG(e.grade), 2) AS average_grade
    FROM student_group_assignment ga
    JOIN enrolment e ON e.student_id = ga.student_id
    GROUP BY ga.group_id
)
SELECT sa.student_id, p.first_name || ' ' || p.last_name AS full_name,
       sg.group_name, ROUND(sa.average_grade, 2) AS avg_student_grade,
       ROUND(ga.average_grade, 2) AS avg_group_grade
FROM student_averages sa
JOIN group_averages ga ON ga.group_id = sa.group_id
JOIN student_group sg ON sg.group_id = sa.group_id
JOIN person p ON p.person_id = sa.person_id
WHERE sa.average_grade > ga.average_grade
ORDER BY sg.group_name, avg_student_grade DESC, full_name, sa.student_id;