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

WITH student_enrolments AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        COUNT(e.course_id) AS course_number
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, p.first_name, p.last_name
),
average_enrolments AS (
    SELECT AVG(course_number) AS avg_number
    FROM student_enrolments
)
SELECT
    se.student_id,
    se.full_name,
    se.course_number,
    ROUND(ae.avg_number, 2) AS avg_number
FROM student_enrolments se
CROSS JOIN average_enrolments ae
WHERE se.course_number > ae.avg_number
ORDER BY
    se.course_number DESC,
    se.full_name ASC,
    se.student_id ASC;
