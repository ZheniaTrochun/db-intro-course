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
    SELECT student_id,
           AVG(grade) AS avg_student_grade
    FROM enrolment
    GROUP BY student_id
),
     group_avg AS (
         SELECT sga.group_id,
                AVG(e.grade) AS avg_group_grade
         FROM student_group_assignment sga
                  INNER JOIN enrolment e USING (student_id)
         GROUP BY sga.group_id
     )
SELECT s.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       sg.group_name,
       ROUND(sa.avg_student_grade, 2)     AS avg_student_grade,
       ROUND(ga.avg_group_grade, 2)       AS avg_group_grade
FROM student s
         INNER JOIN person p USING (person_id)
         INNER JOIN student_avg sa USING (student_id)
         INNER JOIN student_group_assignment sga USING (student_id)
         INNER JOIN student_group sg USING (group_id)
         INNER JOIN group_avg ga USING (group_id)
WHERE sa.avg_student_grade > ga.avg_group_grade
ORDER BY sg.group_name, ROUND(sa.avg_student_grade, 2) DESC, full_name, s.student_id;
