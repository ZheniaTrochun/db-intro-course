-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE prereq_depth AS (
    SELECT
        course_id,
        prerequisite_course_id,
        1 AS lvl
    FROM course_prerequisite

    UNION ALL

    SELECT
        pd.course_id,
        cp.prerequisite_course_id,
        pd.lvl + 1
    FROM prereq_depth pd
    JOIN course_prerequisite cp ON pd.prerequisite_course_id = cp.course_id
)
SELECT
    c.course_id,
    c.course_name,
    COALESCE(MAX(pd.lvl), 0) + 1 AS min_year
FROM course c
LEFT JOIN prereq_depth pd ON c.course_id = pd.course_id
GROUP BY
    c.course_id,
    c.course_name
ORDER BY
    min_year,
    c.course_name;