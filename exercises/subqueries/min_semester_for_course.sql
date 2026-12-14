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
  (
    select min(sg.start_year)
    from enrolment e
    join student_group_assignment sga on e.student_id = sga.student_id
    join student_group sg on sga.group_id = sg.group_id
    where e.course_id = c.course_id
  ) as min_year
from course c
order by min_year asc, c.course_name asc;