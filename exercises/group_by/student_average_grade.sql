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
with student_averages as(
	select student_id, person_id, avg(grade) as avg_student_grade from student
	join enrolment using(student_id)
	group by student_id, person_id
)

select student_id, first_name||' '||last_name as full_name, round(avg_student_grade,2) as avg_student_grade, group_name, 
round(avg(avg_student_grade) over (partition by group_id),2) as avg_group_grade from student_group
join student_group_assignment using(group_id)
join student_averages using(student_id)
join person using(person_id)
order by group_name, full_name, student_id