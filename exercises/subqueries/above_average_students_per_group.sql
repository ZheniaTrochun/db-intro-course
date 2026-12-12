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
with group_avarages as(
	select group_id, round(avg(grade),2) as avg_group_grade from student_group
	join student_group_assignment using(group_id)
	join enrolment using(student_id)
	where grade is not null
	group by group_id
)

select student_id, p.first_name||' '||p.last_name as full_name, group_name, round(avg(grade), 2) as avg_student_grade, avg_group_grade from student 
join person p using(person_id)
join enrolment using(student_id)
join student_group_assignment using(student_id)
join student_group using(group_id)
join group_avarages using (group_id)
where grade is not null
group by student_id, full_name, group_id, group_name, avg_group_grade
having round(avg(grade),2) > avg_group_grade
order by group_name, avg_student_grade desc, full_name, student_id