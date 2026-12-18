-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
WITH RECURSIVE prerequisite_depth(course_id, prerequisite_id, depth) AS (
    SELECT course_id, course_id, 1
    FROM course

    UNION ALL

    SELECT prerequisite_depth.course_id, course_prerequisite.prerequisite_course_id,
           prerequisite_depth.depth + 1
    FROM prerequisite_depth
    JOIN course_prerequisite ON course_prerequisite.course_id = prerequisite_depth.prerequisite_id
)
CYCLE prerequisite_id SET is_cycle USING path
SELECT course_id, course.course_name,
       CASE WHEN NOT BOOL_OR(is_cycle) THEN MAX(depth) END AS min_year
FROM course
JOIN prerequisite_depth USING (course_id)
GROUP BY course.course_id
ORDER BY min_year, course_name;
