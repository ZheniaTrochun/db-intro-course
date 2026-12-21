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

with avg_group_grade as (
    select round(avg(student_avg.student_avg_grade), 2) as avg_group_grade, student_avg.group_id from 
    (
        select avg(enrolment.grade) as student_avg_grade, student_group_assignment.group_id, student_group_assignment.student_id from 
student_group_assignment
join 
enrolment 
on enrolment.student_id = student_group_assignment.student_id
group by student_group_assignment.student_id, student_group_assignment.group_id
    ) as student_avg
group by student_avg.group_id
)

select 
    student.student_id as student_id, 
    person.first_name || ' ' || person.last_name as full_name,
    round(avg(enrolment.grade), 2) as avg_student_grade,
    student_group.group_name as group_name,
    avg_group_grade.avg_group_grade as avg_group_grade  -- це було необхідно
    
from
student 
    join 
student_group_assignment 
    on student.student_id = student_group_assignment.student_id
join 
    student_group 
        on student_group.group_id = student_group_assignment.group_id
join person
on student.person_id = person.person_id
left join enrolment
    on enrolment.student_id = student.student_id
join avg_group_grade on student_group.group_id = avg_group_grade.group_id
group by student.student_id, person.first_name || ' ' || person.last_name, student.student_id, avg_group_grade.avg_group_grade, student_group.group_name
order by student_group.group_name, person.first_name || ' ' || person.last_name, student.student_id