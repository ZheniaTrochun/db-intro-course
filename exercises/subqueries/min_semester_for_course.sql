-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE course_semesters AS (
    SELECT
        c.course_id,
        c.course_name,
        1 AS min_year
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite cp
        WHERE cp.course_id = c.course_id
    )

    UNION ALL

    SELECT
        c.course_id,
        c.course_name,
        cs.min_year + 1 AS min_year
    FROM course c
    INNER JOIN course_prerequisite cp ON cp.course_id = c.course_id
    INNER JOIN course_semesters cs ON cs.course_id = cp.prerequisite_course_id
)
SELECT
    course_id,
    course_name,
    MAX(min_year) AS min_year
FROM course_semesters
GROUP BY course_id, course_name
ORDER BY min_year ASC, course_name ASC;