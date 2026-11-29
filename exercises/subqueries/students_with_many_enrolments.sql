-- Завдання:
--      Знайти всіх студентів, які записані на більше курсів ніж в середньому
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - кількість курсів студента (course_number)
--          - середня кількість курсів серед усіх студентів (avg_number) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--      - кількістю курсів студента (спадання), потім за іменем студента, потім за ідентифікатор студента

-- Рішення:
with student_courses as (
select s.student_id, 
p.first_name || ' ' || p.last_name as full_name,
count(e.course_id) as course_number
from student s
join person p on s.person_id = p.person_id
left join enrolment e on e.student_id = s.student_id
group by s.student_id, p.first_name, p.last_name
),
compared_to_avg as (
select 
student_id,
full_name,
course_number,
avg(course_number) over () as raw_avg
from student_courses
) 
select student_id, full_name, course_number, round(raw_avg, 2) as avg_number from compared_to_avg
where course_number > raw_avg
order by course_number desc, full_name, student_id;