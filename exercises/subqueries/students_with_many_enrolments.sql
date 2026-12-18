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

with student_course_number as (
    select 
        student.student_id as student_id,
        count(enrolment.course_id) as course_number
    from
    student
        left join 
    enrolment
        on enrolment.student_id = student.student_id
    group by student.student_id
),
avg_course_number as (
    select avg(course_number) as avg_number from student_course_number
)
select 
    student.student_id as student_id,
    person.first_name || ' ' || person.last_name as full_name,
    student_course_number.course_number as course_number,
    round(avg_course_number.avg_number, 2) as avg_number
from
student
    join 
person
    on person.person_id = student.person_id
join 
student_course_number
    on student_course_number.student_id = student.student_id
cross join avg_course_number
where student_course_number.course_number > avg_course_number.avg_number
order by student_course_number.course_number desc, person.first_name || ' ' || person.last_name, student.student_id
