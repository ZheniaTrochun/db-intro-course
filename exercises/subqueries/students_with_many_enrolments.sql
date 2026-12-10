-- Завдання:
--      Знайти всіх студентів, які записані на більше курсів ніж в середньому
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - кількість курсів студента (course_number)
--          - середня кількість курсів серед усіх студентів (avg_number) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю курсів студента (спадання), потім за іменем студента, потім за ідентифікатор студента

-- Рішення:
with student_courses as(
select student_id, first_name||' '||last_name as full_name, count(e.course_id) as course_number from student
join person using (person_id) 
left join enrolment e using(student_id)
group by student_id, full_name
),
with_avg as(
select student_id, full_name, course_number, round(avg(course_number)over(),2 ) as avg_number from student_courses

)
select student_id, full_name, course_number, avg_number from with_avg
where course_number > avg_number
order by course_number desc, full_name, student_id