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
	sg.group_id,
	round(avg(e.grade), 2) as avg_student_grade
	from enrolment as e
	inner join student as s on s.student_id = e.student_id
	inner join student_group_assignment as sga on sga.student_id = s.student_id
	inner join student_group as sg on sg.group_id = sga.group_id
	group by s.student_id, sg.group_id
),
group_avg as (
	select
	sg.group_id,
	round(avg(e.grade), 2) as avg_group_grade
	from enrolment as e
	inner join student_group_assignment as sga on sga.student_id = e.student_id
	inner join student_group as sg on sg.group_id = sga.group_id
	group by sg.group_id
)
select
s.student_id as student_id,
p.first_name || ' ' || p.last_name as full_name,
sg.group_name as group_name,
sa.avg_student_grade as avg_student_grade,
ga.avg_group_grade as avg_group_grade
from student_avg as sa
inner join group_avg as ga on ga.group_id = sa.group_id
inner join student as s on s.student_id = sa.student_id
inner join person as p on p.person_id = s.person_id
inner join student_group as sg on sg.group_id = sa.group_id
where sa.avg_student_grade > ga.avg_group_grade
order by group_name, avg_student_grade desc, full_name, student_id