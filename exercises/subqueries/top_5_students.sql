-- Завдання:
--      Знайти топ-5 студентів у кожному курсі за отриманими балами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (student_full_name)
--          - бал (grade)
--          - ранг (rank) - за балом, іменем студента та ідентифікатором студента
--      Результат відсортувати за:
--          - назвою курсу, потім за рангом (зростання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
with ranked_students as(
	select course_name, student_id, first_name|| ' ' ||last_name AS student_full_name, grade,
	row_number() over (partition by course_id
	order by grade desc, first_name|| ' ' ||last_name, student_id) as rank
	from enrolment
	join course using(course_id)
	join student using(student_id)
	join person using(person_id)
	where grade is not null
)
select course_name, student_id, student_full_name, grade, rank from ranked_students
where rank <=5
order by course_name, rank, student_full_name, student_id