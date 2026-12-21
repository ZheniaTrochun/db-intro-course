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
    SELECT cr.course_id, cr.course_name, 1 AS min_year
    FROM course cr
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite cp
        WHERE cp.course_id = cr.course_id
    )
    UNION ALL
    SELECT cr.course_id, cr.course_name, cl.min_year + 1
    FROM course_prerequisite cp
    INNER JOIN course cr ON cr.course_id = cp.course_id
    INNER JOIN course_levels cl ON cl.course_id = cp.prerequisite_course_id
)
SELECT course_id,
       course_name,
       MAX(min_year) AS min_year
FROM course_levels
GROUP BY course_id, course_name
ORDER BY min_year, course_name;
