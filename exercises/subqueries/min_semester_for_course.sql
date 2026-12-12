-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:

with recursive course_levels as (
    select c.course_id, 1 as lvl
    from course c
    where not exists (
        select 1 from course_prerequisite cp
        where cp.course_id = c.course_id
    )
    union all
    select cp.course_id, cl.lvl + 1
    from course_levels cl
    join course_prerequisite cp on cp.prerequisite_course_id = cl.course_id
)
select c.course_id, c.course_name, max(cl.lvl) as min_year
from course_levels cl
join course c on c.course_id = cl.course_id
group by c.course_id, c.course_name
order by min_year, c.course_name;
