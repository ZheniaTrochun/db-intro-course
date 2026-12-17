-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:

with recursive levels as (
    select c.course_id, 1 as lvl
    from course c
    where c.course_id not in (select course_id from course_prerequisite)
    union all
    select cp.course_id, l.lvl + 1
    from course_prerequisite cp
        join levels l on l.course_id = cp.prerequisite_course_id
)
select c.course_id, c.course_name, max(l.lvl) as min_year
from course c
    join levels l on l.course_id = c.course_id
group by c.course_id, c.course_name
order by min_year, c.course_name;