-- Завдання:
--      Знайти студентів, чий середній бал перевищує середній бал їхньої групи
--      Використати два CTE: один для середнього балу студента, інший для середнього балу групи
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - назва групи (group_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - середній бал групи (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - назвою групи, потім за середнім балом студента (спадання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
with student_avg as (
  select
    s.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    p.first_name,
    sga.group_id,
    avg(e.grade) as avg_student_raw
  from enrolment e
  join student s on e.student_id = s.student_id
  join person p on s.person_id = p.person_id
  join student_group_assignment sga on s.student_id = sga.student_id
  where e.grade is not null
  group by s.student_id, p.first_name, p.last_name, sga.group_id
),
group_avg as (
  select
    sga.group_id,
    sg.group_name,
    avg(e.grade) as avg_group_raw
  from student_group sg
  join student_group_assignment sga on sg.group_id = sga.group_id
  join enrolment e on sga.student_id = e.student_id
  where e.grade is not null
  group by sga.group_id, sg.group_name
)
select
  sa.student_id,
  sa.full_name,
  ga.group_name,
  round(sa.avg_student_raw::numeric, 2) as avg_student_grade,
  round(ga.avg_group_raw::numeric, 2) as avg_group_grade
from student_avg sa
join group_avg ga on sa.group_id = ga.group_id
where sa.avg_student_raw > ga.avg_group_raw
order by
  ga.group_name asc,
  avg_student_grade desc,
  sa.first_name asc,
  sa.student_id asc;