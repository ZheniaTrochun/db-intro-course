-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE courses_semesters AS (
    SELECT c.course_id, 1 AS level
    FROM course c
    WHERE NOT EXISTS (
        SELECT 1 FROM course_prerequisite cp WHERE cp.course_id = c.course_id
    )
    UNION ALL
    SELECT cp.course_id, cs.level + 1 AS level
    FROM courses_semesters cs
    JOIN course_prerequisite cp ON cs.course_id = cp.prerequisite_course_id
)
SELECT c.course_id, c.course_name, MAX(cs.level) AS min_year
FROM courses_semesters cs
JOIN course c USING (course_id)
GROUP BY c.course_id
ORDER BY min_year ASC, c.course_name;

-- про рекурсивний вид СТЕ я трішки піддивилася в scripts/subqueries.sql і в 7 лекції (^_____^) (lectures/07 - Subqueries and CTE)