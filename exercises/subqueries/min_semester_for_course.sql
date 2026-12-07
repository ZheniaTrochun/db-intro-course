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
    1 AS year_num
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite cp
        WHERE cp.course_id = c.course_id
    )

    UNION

    SELECT
    c.course_id,
    c.course_name,
    cy.year_num + 1 AS year_num
    FROM course_prerequisite cp
    JOIN course_years cy ON cp.prerequisite_course_id = cy.course_id
    JOIN course c ON cp.course_id = c.course_id
)
SELECT
course_id,
course_name,
MAX(year_num) AS min_year
FROM course_years
GROUP BY course_id,  course_name
ORDER BY min_year, course_name;