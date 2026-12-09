-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
with recursive course_level as (
    select course_id, 1 as level
    from course
    union all
    select cp.course_id, cl.level + 1
    from course_prerequisite cp
    join course_level cl on cl.course_id = cp.prerequisite_course_id
)
select c.course_id, c.course_name, max(cl.level) as min_year
from course c
join course_level cl on cl.course_id = c.course_id
group by c.course_id, c.course_name
order by min_year, c.course_name;
