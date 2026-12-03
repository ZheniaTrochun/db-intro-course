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
WITH avg_student AS (
    SELECT sga.student_id, ROUND(AVG(e.grade), 2) AS avg_student_grade
    FROM student_group_assignment sga
    JOIN enrolment e USING (student_id)
    WHERE e.grade IS NOT NULL
    GROUP BY sga.student_id
), avg_group AS (
    SELECT sg.group_id, ROUND(AVG(e.grade), 2) AS avg_group_grade
    FROM student_group sg
    JOIN student_group_assignment sga USING (group_id)
    JOIN enrolment e USING (student_id)
    WHERE e.grade IS NOT NULL
    GROUP BY sg.group_id
)
SELECT s.student_id, p.first_name || ' ' || p.last_name AS full_name, sg.group_name, avg_student.avg_student_grade, avg_group.avg_group_grade
FROM student_group_assignment sga
JOIN student s USING (student_id)
JOIN person p USING (person_id)
JOIN student_group sg USING (group_id)
JOIN avg_student USING (student_id)
JOIN avg_group USING (group_id)
WHERE avg_student.avg_student_grade > avg_group.avg_group_grade
ORDER BY sg.group_name, avg_student.avg_student_grade DESC, full_name, sga.student_id;