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
WITH enrolment_counts AS (
    SELECT s.student_id, s.person_id, COUNT(e.course_id) AS course_number
    FROM student s
    LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, s.person_id
), averages AS (
    SELECT ec.*, AVG(ec.course_number) OVER () AS average_number
    FROM enrolment_counts ec
)
SELECT a.student_id, p.first_name || ' ' || p.last_name AS full_name,
       a.course_number, ROUND(a.average_number, 2) AS avg_number
FROM averages a
JOIN person p ON p.person_id = a.person_id
WHERE a.course_number > a.average_number
ORDER BY a.course_number DESC, full_name, a.student_id;