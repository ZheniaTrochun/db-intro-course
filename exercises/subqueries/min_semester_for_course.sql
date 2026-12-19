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
    -- курси без пре-реквізитів починаються з 1-го року
    SELECT c.course_id, 1 AS level
    FROM course c
    WHERE NOT EXISTS (SELECT 1 FROM course_prerequisite cp WHERE cp.course_id = c.course_id)

    UNION ALL

    -- курс можна читати на рік пізніше, ніж його пре-реквізит
    SELECT cp.course_id, cl.level + 1
    FROM course_prerequisite cp
             JOIN course_levels cl ON cl.course_id = cp.prerequisite_course_id)
SELECT c.course_id,
       c.course_name,
       (SELECT MAX(cl.level) FROM course_levels cl WHERE cl.course_id = c.course_id) AS min_year
FROM course c
ORDER BY min_year, c.course_name;
