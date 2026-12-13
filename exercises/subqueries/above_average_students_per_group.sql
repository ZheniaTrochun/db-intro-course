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
WITH student_avg AS (
    SELECT student_id, AVG(grade) AS avg_grade
    FROM enrolment
    GROUP BY student_id
),
group_avg AS (
    SELECT sga.group_id, AVG(e.grade) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON e.student_id = sga.student_id
    GROUP BY sga.group_id
)
SELECT s.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       g.group_name,
       ROUND(sa.avg_grade, 2) AS avg_student_grade,
       ROUND(ga.avg_grade, 2) AS avg_group_grade
FROM student_avg sa
JOIN student s ON s.student_id = sa.student_id
JOIN person p ON p.person_id = s.person_id
JOIN student_group_assignment sga ON sga.student_id = s.student_id
JOIN student_group g ON g.group_id = sga.group_id
JOIN group_avg ga ON ga.group_id = g.group_id
WHERE sa.avg_grade > ga.avg_grade
ORDER BY g.group_name, avg_student_grade DESC, full_name, s.student_id;
