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
select s.student_id,
p.first_name || ' ' || p.last_name as full_name,
sga.group_id,
avg(e.grade) as avg_student_grade
from student s
join person p on s.person_id = p.person_id
join student_group_assignment sga on sga.student_id = s.student_id
join enrolment e on s.student_id = e.student_id
where e.grade is not null
group by s.student_id, p.first_name, p.last_name, sga.group_id
),
group_avg as (
select sg.group_id,
sg.group_name,
avg(e.grade) as avg_group_grade
from
student_group sg
join student_group_assignment sga on sg.group_id = sga.group_id
join enrolment e on e.student_id = sga.student_id
where e.grade is not null
group by sg.group_id
)
select student_id, full_name, group_name, round(avg_student_grade,2) as avg_student_grade, round(avg_group_grade,2) as avg_group_grade from 
student_avg sa
join group_avg ga on sa.group_id = ga.group_id
where round(sa.avg_student_grade, 2) > round(ga.avg_group_grade, 2)
order by group_name, avg_student_grade desc, full_name, student_id