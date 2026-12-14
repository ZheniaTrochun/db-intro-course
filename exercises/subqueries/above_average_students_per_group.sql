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
    SELECT student_id, ROUND(AVG(grade), 2) AS avg_grade
    FROM enrolment
    GROUP BY student_id
), group_averages AS (
    SELECT a.group_id, ROUND(AVG(e.grade), 2) AS avg_grade
    FROM student_group_assignment AS a
    JOIN enrolment AS e USING (student_id)
    GROUP BY a.group_id
)
SELECT s.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       g.group_name,
       sa.avg_grade AS avg_student_grade,
       ga.avg_grade AS avg_group_grade
FROM student AS s
JOIN person AS p USING (person_id)
JOIN student_group_assignment AS a USING (student_id)
JOIN student_group AS g USING (group_id)
JOIN student_averages AS sa USING (student_id)
JOIN group_averages AS ga USING (group_id)
WHERE sa.avg_grade > ga.avg_grade
ORDER BY g.group_name, avg_student_grade DESC, full_name, s.student_id;
