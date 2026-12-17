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
WITH student_courses AS (
    SELECT
        s.student_id,
        pe.first_name || ' ' || pe.last_name AS full_name,
        COUNT(e.course_id) AS course_number
    FROM student AS s
    JOIN person AS pe
        ON s.person_id = pe.person_id
    LEFT JOIN enrolment AS e
        ON s.student_id = e.student_id
    GROUP BY s.student_id, pe.first_name, pe.last_name
),
overall_avg AS (
    SELECT AVG(course_number) AS avg_number
    FROM student_courses
)
SELECT
    sc.student_id,
    sc.full_name,
    sc.course_number,
    ROUND(oa.avg_number, 2) AS avg_number
FROM student_courses AS sc
CROSS JOIN overall_avg AS oa
WHERE sc.course_number > oa.avg_number
ORDER BY sc.course_number DESC, sc.full_name ASC, sc.student_id ASC;