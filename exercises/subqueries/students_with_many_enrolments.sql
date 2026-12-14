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
SELECT *
FROM (
    SELECT s.student_id,
           p.first_name || ' ' || p.last_name AS full_name,
           COUNT(*) AS course_number,
           ROUND(AVG(COUNT(*)) OVER ()::numeric, 2) AS avg_number
    FROM enrolment e
    JOIN student s ON s.student_id = e.student_id
    JOIN person p ON p.person_id = s.person_id
    GROUP BY s.student_id, p.first_name, p.last_name
) t
WHERE course_number > avg_number
ORDER BY course_number DESC, full_name, student_id;
