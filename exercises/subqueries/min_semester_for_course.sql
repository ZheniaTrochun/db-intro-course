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
select c.course_id,
1 as min_year
from course c
where not exists (
select 1
from course_prerequisite cp
where cp.course_id = c.course_id
)
union all
select cp.course_id,
cl.min_year + 1 as min_year
from course_prerequisite cp 
join course_level cl on cl.course_id = cp.prerequisite_course_id
),
course_min_year as (
select course_id,
max(min_year) as min_year
from course_level
group by course_id
)
select c.course_id,
c.course_name,
coalesce(cmy.min_year, 1) as min_year
from course c
left join course_min_year cmy on cmy.course_id = c.course_id
order by min_year asc, c.course_name asc;