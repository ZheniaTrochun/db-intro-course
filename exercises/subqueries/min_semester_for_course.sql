-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
with recursive course_levels as(
select c.course_id, c.course_name, 1 as min_year from course c
where not exists(select 1 from course_prerequisite cp where cp.course_id = c.course_id)
union all
select c.course_id, c.course_name, cl.min_year + 1 as min_year from course_prerequisite cp
join course_levels cl on(cp.prerequisite_course_id = cl.course_id)
join course c on cp.course_id = c.course_id
)
select course_id, course_name, max(min_year) as min_year from course_levels
group by course_id, course_name
order by min_year, course_name