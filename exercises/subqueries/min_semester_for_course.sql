-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE course_years AS (
    SELECT
        c.course_id,
        c.course_name,
        1 AS min_year
    FROM course c
    LEFT JOIN course_prerequisite cp ON c.course_id = cp.course_id
    WHERE cp.prerequisite_course_id IS NULL

    UNION ALL

    SELECT
        c.course_id,
        c.course_name,
        cy.min_year + 1 AS min_year
    FROM course c
    JOIN course_prerequisite cp ON c.course_id = cp.course_id
    JOIN course_years cy ON cp.prerequisite_course_id = cy.course_id
)
SELECT
    course_id,
    course_name,
    MAX(min_year) AS min_year
FROM course_years
GROUP BY course_id, course_name
ORDER BY min_year, course_name;