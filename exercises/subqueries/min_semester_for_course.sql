-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:


with recursive course_dependencies as (
    select
        course_id,
        1 as level
    from course c
    where not exists (
        select 1
        from course_prerequisite cp
        where cp.course_id = c.course_id
    )

    union all

    select
        cp.course_id,
        cd.level + 1 as level
    from course_dependencies cd
        join course_prerequisite cp
            on cd.course_id = cp.prerequisite_course_id
)

select
    c.course_id,
    c.course_name,
    max(cd.level) as min_year
from course_dependencies cd
    join course c using (course_id)
group by c.course_id, c.course_name
order by min_year, c.course_name;