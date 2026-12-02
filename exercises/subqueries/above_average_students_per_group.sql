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
select s.student_id, p.first_name || ' ' || p.last_name as full_name, sga.group_id, avg(e.grade) as avg_grade
from student s
inner join person p using (person_id)
inner join student_group_assignment sga using (student_id)
inner join enrolment e using (student_id)
group by s.student_id, full_name, sga.group_id ),
  
group_avg as (
select sga.group_id, avg(e.grade) as avg_grade
from student_group_assignment sga
inner join enrolment e using (student_id)
group by sga.group_id )
  
select sa.student_id, sa.full_name, sg.group_name, round(sa.avg_grade, 2) as avg_student_grade, round(ga.avg_grade, 2) as avg_group_grade
from student_avg sa
inner join group_avg ga using (group_id)
inner join student_group sg using (group_id)
where sa.avg_grade > ga.avg_grade
order by sg.group_name, sa.avg_grade desc, sa.full_name, sa.student_id;
