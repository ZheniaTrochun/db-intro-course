-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE CourseSemesters AS (
    SELECT
        course_id,
        1 AS semester
    FROM course
    WHERE course_id NOT IN (SELECT course_id FROM course_prerequisite)

    UNION ALL
    SELECT
        cp.course_id,
        cs.semester + 1
    FROM CourseSemesters cs
    JOIN course_prerequisite cp ON cs.course_id = cp.prerequisite_course_id
)
SELECT
    c.course_id,
    c.course_name,
    MAX(cs.semester) AS min_year
FROM course c
JOIN CourseSemesters cs ON c.course_id = cs.course_id
GROUP BY c.course_id, c.course_name
ORDER BY min_year, c.course_name;