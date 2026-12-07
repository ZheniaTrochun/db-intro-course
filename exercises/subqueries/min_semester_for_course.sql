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
    SELECT course_id, 1 AS sem
    FROM course

    UNION

    SELECT cp.course_id, cl.sem + 1
    FROM course_levels cl
    JOIN course_prerequisite cp ON cl.course_id = cp.prerequisite_course_id
)
SELECT
    c.course_id,
    c.course_name,
    MAX(cl.sem) AS min_year
FROM course c
JOIN course_levels cl ON c.course_id = cl.course_id
GROUP BY c.course_id, c.course_name
ORDER BY min_year, c.course_name;