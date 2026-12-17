-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE course_levels (course_id, study_year) AS (
    SELECT c.course_id, 1
    FROM course AS c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite AS cp
        WHERE cp.course_id = c.course_id
    )

    UNION

    SELECT cp.course_id, cl.study_year + 1
    FROM course_levels AS cl
    JOIN course_prerequisite AS cp
        ON cp.prerequisite_course_id = cl.course_id
)
SELECT
    c.course_id,
    c.course_name,
    MAX(cl.study_year) AS min_year
FROM course AS c
JOIN course_levels AS cl USING (course_id)
GROUP BY c.course_id
ORDER BY min_year, c.course_name;
