-- Завдання:
--      Знайти всіх студентів, які записані на більше курсів ніж в середньому
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - кількість курсів студента (course_number)
--          - середня кількість курсів серед усіх студентів (avg_number) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю курсів студента (спадання), потім за іменем студента, потім за ідентифікатор студента

-- Рішення:
select
  sc.student_id,
  sc.full_name,
  sc.course_number,
  round((
    select avg(cnt)
    from (
      select count(e2.course_id) as cnt
      from student s2
      left join enrolment e2 on s2.student_id = e2.student_id
      group by s2.student_id
    ) all_students
  ), 2) as avg_number
from (
  select
    s.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    p.first_name,
    count(e.course_id) as course_number
  from student s
  join person p on s.person_id = p.person_id
  left join enrolment e on s.student_id = e.student_id
  group by s.student_id, p.first_name, p.last_name
) sc
where sc.course_number > (
  select avg(cnt)
  from (
    select count(e2.course_id) as cnt
    from student s2
    left join enrolment e2 on s2.student_id = e2.student_id
    group by s2.student_id
  ) all_students
)
order by sc.course_number desc, sc.first_name asc, sc.student_id asc;