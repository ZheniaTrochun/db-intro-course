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
),
group_grades AS (
    SELECT group_id, ROUND(AVG(grade), 2) AS avg_group_grade
    FROM student_group_assignment
    JOIN enrolment USING (student_id)
    GROUP BY group_id
)
SELECT student_id,
       person.first_name || ' ' || person.last_name AS full_name,
       student_group.group_name,
       student_grades.avg_student_grade,
       group_grades.avg_group_grade
FROM student_grades
JOIN student USING (student_id)
JOIN person USING (person_id)
JOIN student_group_assignment USING (student_id)
JOIN student_group USING (group_id)
JOIN group_grades USING (group_id)
WHERE student_grades.avg_student_grade > group_grades.avg_group_grade
ORDER BY group_name, avg_student_grade DESC, full_name, student_id;
