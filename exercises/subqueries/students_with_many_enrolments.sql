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
        s.student_id AS student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        COUNT(DISTINCT e.course_id) AS course_number
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    LEFT JOIN enrolment e USING(student_id)
    GROUP BY s.student_id, p.first_name, p.last_name
),
with_avg AS (
    SELECT
        sc.student_id AS student_id,
        sc.full_name AS full_name,
        sc.course_number AS course_number,
        AVG(sc.course_number) OVER () AS avg_number
    FROM student_courses sc
)
SELECT w.student_id AS student_id,
    w.full_name AS full_name,
    w.course_number AS course_number,
    ROUND(w.avg_number, 2) AS avg_number
FROM with_avg w
WHERE w.course_number > w.avg_number
ORDER BY w.course_number DESC, w.full_name, w.student_id;
