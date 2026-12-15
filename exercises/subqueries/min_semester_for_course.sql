-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:

WITH RECURSIVE course_semesters AS (
    SELECT
        c.course_id,
        1 AS min_year
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1
        FROM course_prerequisite cp
        WHERE cp.course_id = c.course_id
    )

    UNION ALL

    SELECT
        cp.course_id,
        cs.min_year + 1
    FROM course_prerequisite cp
    JOIN course_semesters cs
        ON cp.prerequisite_course_id = cs.course_id
)
SELECT
    c.course_id,
    c.course_name,
    MAX(cs.min_year) AS min_year
FROM course c
JOIN course_semesters cs
    ON c.course_id = cs.course_id
GROUP BY
    c.course_id,
    c.course_name
ORDER BY
    min_year ASC,
    c.course_name;
