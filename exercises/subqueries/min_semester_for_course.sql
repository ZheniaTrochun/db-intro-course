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
    SELECT course.course_id,
           course.course_name,
           1 AS min_year
    FROM course
    LEFT JOIN course_prerequisite ON course.course_id = course_prerequisite.course_id
    WHERE course_prerequisite.course_id IS NULL
    UNION
    SELECT course.course_id,
           course.course_name,
           course_levels.min_year + 1 AS min_year
    FROM course_levels
    INNER JOIN course_prerequisite ON course_levels.course_id = course_prerequisite.prerequisite_course_id
    INNER JOIN course ON course_prerequisite.course_id = course.course_id
)
SELECT course_id,
       course_name,
       MAX(min_year) AS min_year
FROM course_levels
GROUP BY course_id, course_name
ORDER BY min_year ASC, course_name;