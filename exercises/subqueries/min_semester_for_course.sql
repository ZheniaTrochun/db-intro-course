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
        c.course_name,
        1 AS lvl,
        ARRAY[c.course_id] AS path
    FROM course c

    UNION ALL

    SELECT
        c.course_id,
        c.course_name,
        cl.lvl + 1 AS lvl,
        cl.path || c.course_id
    FROM course_prerequisite cp
    INNER JOIN course_levels cl ON cp.prerequisite_course_id = cl.course_id
    INNER JOIN course c ON cp.course_id = c.course_id
    WHERE NOT c.course_id = ANY(cl.path)
)
SELECT
    course_id,
    course_name,
    max(lvl) AS min_year
FROM course_levels
GROUP BY course_id, course_name
ORDER BY min_year ASC, course_name;