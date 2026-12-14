-- Завдання:
--      Для кожного курсу знайти мінімальний семестр, в якому він може читатись
--      Очікувані колонки результату:
--          - ідентифікатор курсу (course_id)
--          - назва курсу (course_name)
--          - мінімальний рік (min_year)
--      Результат відсортувати за:
--          - мінімальним роком (зростання), потім за назвою курсу

-- Рішення:
select
  c.course_id,
  c.course_name,
  min(date_part('year', e.created_at)::int) as min_year
from course c
left join enrolment e on c.course_id = e.course_id
group by c.course_id, c.course_name
order by min_year asc, c.course_name asc;