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
    SELECT student_id, AVG(grade) AS avg_grade
    FROM enrolment
    GROUP BY student_id
)
SELECT student_id,
       person.first_name || ' ' || person.last_name AS full_name,
       ROUND(student_grades.avg_grade, 2) AS avg_student_grade,
       student_group.group_name,
       CASE WHEN group_id IS NOT NULL THEN
           ROUND(AVG(student_grades.avg_grade) OVER (PARTITION BY group_id), 2)
       END AS avg_group_grade
FROM student
JOIN person USING (person_id)
LEFT JOIN student_grades USING (student_id)
LEFT JOIN student_group_assignment USING (student_id)
LEFT JOIN student_group USING (group_id)
ORDER BY group_name, full_name, student_id;
