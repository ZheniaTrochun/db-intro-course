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
WITH student_averages AS (
    SELECT student_id, AVG(grade) AS avg_grade
    FROM enrolment
    GROUP BY student_id
)
SELECT s.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       ROUND(sa.avg_grade, 2) AS avg_student_grade,
       g.group_name,
       ROUND(AVG(sa.avg_grade) OVER (PARTITION BY g.group_id), 2) AS avg_group_grade
FROM student AS s
JOIN person AS p USING (person_id)
JOIN student_group_assignment AS a USING (student_id)
JOIN student_group AS g USING (group_id)
LEFT JOIN student_averages AS sa USING (student_id)
ORDER BY g.group_name, full_name, s.student_id;
