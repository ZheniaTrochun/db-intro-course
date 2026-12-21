-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:

with recursive course_tree as (
    select course.course_id as course_id, 1 as min_year
    from course
    where not exists (
        select 1 from course_prerequisite
        where course_prerequisite.course_id = course.course_id
    )
    union all
    select course_prerequisite.course_id as course_id, course_tree.min_year + 1 as min_year
    from
    course_prerequisite
        join 
    course_tree
        on course_tree.course_id = course_prerequisite.prerequisite_course_id
)
select 
    course.course_id as course_id,
    course.course_name as course_name,
    max(course_tree.min_year) as min_year
from
course
    join 
course_tree
    on course_tree.course_id = course.course_id
group by course.course_id, course.course_name
order by min_year, course.course_name
