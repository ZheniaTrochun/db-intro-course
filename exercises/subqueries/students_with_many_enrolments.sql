-- Завдання:
--      Знайти всіх студентів, які записані на більше курсів ніж в середньому
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - кількість курсів студента (course_number)
--          - середня кількість курсів серед усіх студентів (avg_number) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю курсів студента (спадання), потім за іменем студента, потім за ідентифікатор студента

-- Рішення:

WITH course_counts AS (
    SELECT s.student_id, s.person_id, COUNT(e.course_id) AS course_number
    FROM student AS s
    LEFT JOIN enrolment AS e ON e.student_id = s.student_id
    GROUP BY s.student_id, s.person_id
), course_average AS (
    SELECT AVG(course_number) AS avg_number
    FROM course_counts
)
SELECT cc.student_id, p.first_name || ' ' || p.last_name AS full_name, cc.course_number, ROUND(ca.avg_number, 2) AS avg_number
FROM course_counts AS cc
JOIN person AS p ON cc.person_id = p.person_id
CROSS JOIN course_average AS ca
WHERE cc.course_number > ca.avg_number
ORDER BY cc.course_number DESC, full_name ASC, cc.student_id ASC;
