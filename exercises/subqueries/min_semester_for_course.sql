-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:

with recursive courses_year as (
    select course_id, 1 as year
    from course c
    where not exists (
        select 1
        from course_prerequisite cp
        where cp.course_id = c.course_id
    )
    union all
    select cp.course_id, cmy.year + 1 as year
    from courses_year cmy
        join course_prerequisite cp 
            on cp.prerequisite_course_id = cmy.course_id
)
select c.course_id, c.course_name, max(year) as min_year
from courses_year
    join course c using (course_id)
group by c.course_id
order by min_year asc, course_name
