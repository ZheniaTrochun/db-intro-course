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
    select student_id, round(avg(grade), 2) as avg_grade
    from enrolment
    group by student_id
),
     group_avg as (
         select sga.group_id, round(avg(e.grade), 2) as avg_grade
         from student_group_assignment sga
             join enrolment e on e.student_id = sga.student_id
         group by sga.group_id
     )
select s.student_id,
       ps.first_name || ' ' || ps.last_name as full_name,
       g.group_name,
       sa.avg_grade as avg_student_grade,
       ga.avg_grade as avg_group_grade
from student s
    join person ps on ps.person_id = s.person_id
    join student_avg sa on sa.student_id = s.student_id
    join student_group_assignment sga on sga.student_id = s.student_id
    join student_group g on g.group_id = sga.group_id
    join group_avg ga on ga.group_id = sga.group_id
where sa.avg_grade > ga.avg_grade
order by g.group_name, avg_student_grade desc, full_name, s.student_id;