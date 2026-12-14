-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE course_paths (course_id, study_year) AS (
    SELECT c.course_id, 1
    FROM course AS c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite AS cp
        WHERE cp.course_id = c.course_id
    )

    UNION

    SELECT cp.course_id, path.study_year + 1
    FROM course_paths AS path
    JOIN course_prerequisite AS cp ON cp.prerequisite_course_id = path.course_id
)
SELECT c.course_id, c.course_name, MAX(path.study_year) AS min_year
FROM course_paths AS path
JOIN course AS c USING (course_id)
GROUP BY c.course_id
ORDER BY min_year, c.course_name;
