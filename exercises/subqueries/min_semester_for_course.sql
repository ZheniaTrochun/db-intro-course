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
        1 AS level
    FROM course c
    LEFT JOIN course_prerequisite cp 
        ON c.course_id = cp.course_id
    WHERE cp.prerequisite_course_id IS NULL

    UNION ALL

    SELECT 
        c.course_id,
        c.course_name,
        cl.level + 1
    FROM course c
    JOIN course_prerequisite cp 
        ON c.course_id = cp.course_id
    JOIN course_levels cl 
        ON cp.prerequisite_course_id = cl.course_id
)
SELECT 
    course_id,
    course_name,
    MAX(level) AS min_year
FROM course_levels
GROUP BY 
    course_id,
    course_name
ORDER BY 
    min_year ASC,
    course_name ASC;
