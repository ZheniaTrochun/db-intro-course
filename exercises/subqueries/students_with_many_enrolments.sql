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
    SELECT student_id, COUNT(enrolment.course_id) AS course_number
    FROM student
    LEFT JOIN enrolment USING (student_id)
    GROUP BY student_id
),
average_count AS (
    SELECT AVG(course_number) AS avg_number
    FROM course_counts
)
SELECT student_id,
       person.first_name || ' ' || person.last_name AS full_name,
       course_counts.course_number,
       ROUND(average_count.avg_number, 2) AS avg_number
FROM course_counts
JOIN student USING (student_id)
JOIN person USING (person_id)
CROSS JOIN average_count
WHERE course_counts.course_number > average_count.avg_number
ORDER BY course_number DESC, full_name, student_id;
