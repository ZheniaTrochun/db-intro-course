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
WITH student_counts AS (
    SELECT s.student_id, COUNT(e.course_id) AS course_number
    FROM student AS s
    LEFT JOIN enrolment AS e USING (student_id)
    GROUP BY s.student_id
), overall AS (
    SELECT AVG(course_number) AS avg_number
    FROM student_counts
)
SELECT counts.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       counts.course_number,
       ROUND(overall.avg_number, 2) AS avg_number
FROM student_counts AS counts
JOIN student AS s USING (student_id)
JOIN person AS p USING (person_id)
CROSS JOIN overall
WHERE counts.course_number > overall.avg_number
ORDER BY counts.course_number DESC, full_name, counts.student_id;
