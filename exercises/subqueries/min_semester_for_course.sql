-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:

WITH RECURSIVE course_terms AS (
    SELECT c.course_id, 1 AS term
    FROM course AS c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite AS cp
        WHERE cp.course_id = c.course_id
    )
    UNION
    SELECT cp.course_id, t.term + 1
    FROM course_terms AS t
    JOIN course_prerequisite AS cp ON t.course_id = cp.prerequisite_course_id
)
SELECT c.course_id, c.course_name, MAX(t.term) AS min_year
FROM course_terms AS t
JOIN course AS c ON c.course_id = t.course_id
GROUP BY c.course_id
ORDER BY min_year ASC, c.course_name ASC;
