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
        c.course_id,
        1 as lvl
    from course as c
    where not exists (
        select 1
        from course_prerequisite as cp
        where cp.course_id = c.course_id
    )

    union

    select
        cp.course_id,
        cd.lvl + 1
    from course_depth as cd
    inner join course_prerequisite as cp
        on cp.prerequisite_course_id = cd.course_id
)
select
    c.course_id,
    c.course_name,
    max(cd.lvl) as min_year
from course_depth as cd
inner join course as c
    on c.course_id = cd.course_id
group by c.course_id, c.course_name
order by min_year asc, c.course_name asc;