-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
with recursive course_depth as (
    select
        course_id,
        course_name,
        1 as depth
    from course

    union

    select
        c.course_id,
        c.course_name,
        cd.depth + 1 as depth
    from course_depth cd
    inner join course_prerequisite cp on cd.course_id = cp.prerequisite_course_id
    inner join course c on cp.course_id = c.course_id
)
select
    course_id,
    course_name,
    max(depth) as min_year
from course_depth
group by course_id, course_name
order by min_year, course_name;
