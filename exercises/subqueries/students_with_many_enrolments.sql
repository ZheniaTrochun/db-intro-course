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
WITH StudentCourseCount AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        COUNT(e.course_id) AS course_number
    FROM student s
    JOIN person p ON s.person_id = p.person_id
    JOIN enrolment e ON s.student_id = e.student_id
    GROUP BY s.student_id, p.first_name, p.last_name
),
AverageCourseCount AS (
    SELECT
        AVG(course_number) AS avg_number
    FROM StudentCourseCount
)
SELECT
    scc.student_id,
    scc.full_name,
    scc.course_number,
    ROUND(acc.avg_number, 2) AS avg_number
FROM StudentCourseCount scc
CROSS JOIN AverageCourseCount acc
WHERE scc.course_number > acc.avg_number
ORDER BY scc.course_number DESC, scc.full_name, scc.student_id;