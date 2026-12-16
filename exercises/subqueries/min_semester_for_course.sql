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
    SELECT c.course_id, 1 AS min_year, ARRAY[c.course_id] AS path
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1 FROM course_prerequisite cp WHERE cp.course_id = c.course_id
    )
    UNION ALL
    SELECT cp.course_id, cl.min_year + 1, cl.path || cp.course_id
    FROM course_levels cl
    JOIN course_prerequisite cp ON cp.prerequisite_course_id = cl.course_id
    WHERE NOT cp.course_id = ANY(cl.path)
)
SELECT c.course_id, c.course_name, MAX(cl.min_year) AS min_year
FROM course c
JOIN course_levels cl ON cl.course_id = c.course_id
GROUP BY c.course_id, c.course_name
ORDER BY min_year, c.course_name;