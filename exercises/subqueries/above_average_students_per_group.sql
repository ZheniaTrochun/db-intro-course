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
    select e.student_id,
           avg(e.grade) as avg_grade
    from enrolment e
    where e.grade is not null
    group by e.student_id
),
group_avg as (
    select sga.group_id,
           avg(e.grade) as avg_grade
    from student_group_assignment sga
    join enrolment e on e.student_id = sga.student_id
    where sga.assignment_status <> 'inactive'
      and e.grade is not null
    group by sga.group_id
)
select s.student_id,
       p.first_name || ' ' || p.last_name as full_name,
       g.group_name,
       round(sa.avg_grade, 2)             as avg_student_grade,
       round(ga.avg_grade, 2)             as avg_group_grade
from student s
join person p                     on p.person_id = s.person_id
join student_group_assignment sga on sga.student_id = s.student_id
                                 and sga.assignment_status <> 'inactive'
join student_group g              on g.group_id = sga.group_id
join student_avg sa               on sa.student_id = s.student_id
join group_avg ga                 on ga.group_id = g.group_id
where sa.avg_grade > ga.avg_grade
order by g.group_name,
         sa.avg_grade desc,
         full_name,
         s.student_id;
