-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE course_levels AS (
    SELECT
        c.course_id,
        1 AS level
    FROM course AS c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite AS cp
        WHERE cp.course_id = c.course_id
    )

    UNION ALL

    SELECT
        cp.course_id,
        cl.level + 1
    FROM course_prerequisite AS cp
    JOIN course_levels AS cl
        ON cl.course_id = cp.prerequisite_course_id
)
SELECT
    c.course_id,
    c.course_name,
    MAX(cl.level) AS min_year
FROM course AS c
JOIN course_levels AS cl
    ON cl.course_id = c.course_id
GROUP BY c.course_id, c.course_name
ORDER BY min_year, c.course_name;