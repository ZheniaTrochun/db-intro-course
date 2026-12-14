-- Завдання:
--      Для кожного студента знайти його середній бал у порівнянні з середнім балом по групі
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - назва групи (group_name)
--          - середній бал по групі (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - за назвою групи, потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
with student_avg as (
  select
    student_id,
    avg(grade) as avg_grade
  from enrolment
  group by student_id
),
group_avg as (
  select
    sga.group_id,
    avg(e.grade) as avg_grade
  from student_group_assignment sga
  join enrolment e on sga.student_id = e.student_id
  group by sga.group_id
)
select
  s.student_id,
  p.first_name || ' ' || p.last_name as full_name,
  round(sa.avg_grade, 2) as avg_student_grade,
  sg.group_name,
  round(ga.avg_grade, 2) as avg_group_grade
from student s
join person p on s.person_id = p.person_id
join student_avg sa on s.student_id = sa.student_id
join student_group_assignment sga on s.student_id = sga.student_id
join student_group sg on sga.group_id = sg.group_id
join group_avg ga on sg.group_id = ga.group_id
order by sg.group_name, full_name, s.student_id;