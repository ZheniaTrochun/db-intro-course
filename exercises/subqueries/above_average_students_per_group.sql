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
    SELECT student_id, AVG(grade) AS avg_grade
    FROM enrolment
    GROUP BY student_id
),
group_grades AS (
    SELECT a.group_id, AVG(e.grade) AS avg_grade
    FROM student_group_assignment a
    JOIN enrolment e ON a.student_id = e.student_id
    GROUP BY a.group_id
)
SELECT
    s.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    g.group_name,
    ROUND(sg.avg_grade, 2) AS avg_student_grade,
    ROUND(gg.avg_grade, 2) AS avg_group_grade
FROM student s
JOIN person p ON s.person_id = p.person_id
JOIN student_group_assignment a ON s.student_id = a.student_id
JOIN student_group g ON a.group_id = g.group_id
JOIN student_grades sg ON s.student_id = sg.student_id
JOIN group_grades gg ON g.group_id = gg.group_id
WHERE ROUND(sg.avg_grade, 2) > ROUND(gg.avg_grade, 2)
ORDER BY g.group_name, avg_student_grade DESC,
         full_name, s.student_id;
