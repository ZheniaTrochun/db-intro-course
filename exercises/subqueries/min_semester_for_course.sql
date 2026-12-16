-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE chain AS (
    SELECT course_id, 1 AS level
    FROM course
    UNION
    SELECT cp.course_id, ch.level + 1
    FROM course_prerequisite cp
    JOIN chain ch ON ch.course_id = cp.prerequisite_course_id
)
SELECT c.course_id,
       c.course_name,
       MAX(ch.level) AS min_year
FROM course c
JOIN chain ch ON ch.course_id = c.course_id
GROUP BY c.course_id, c.course_name
ORDER BY min_year, c.course_name;
