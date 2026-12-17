-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE course_year as(
    SELECT 
        c.course_id,
        c.course_name,
        1 as min_year
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite cp
        WHERE cp.course_id = c.course_id
    )

    UNION ALL

    SELECT
        c.course_id,
        c.course_name,
        cy.min_year + 1 as min_year
    FROM course c
    JOIN course_prerequisite cp
        ON c.course_id = cp.course_id
    JOIN course_year cy
        ON cp.prerequisite_course_id = cy.course_id
)
SELECT 
    course_id,
    course_name,
    MAX(min_year) as min_year
FROM course_year
GROUP BY course_id, course_name
ORDER BY min_year, course_name;