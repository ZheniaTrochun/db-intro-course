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

with avg_student_grade as (
    select student_id, avg(grade) as avg_student_grade
    from enrolment
    group by student_id
),
avg_group_grade as (
    select student_group_assignment.group_id as group_id, avg(enrolment.grade) as avg_group_grade
    from
    student_group_assignment
        join 
    enrolment
        on enrolment.student_id = student_group_assignment.student_id
    group by student_group_assignment.group_id
)
select 
    student.student_id as student_id,
    person.first_name || ' ' || person.last_name as full_name,
    student_group.group_name as group_name,
    round(avg_student_grade.avg_student_grade, 2) as avg_student_grade,
    round(avg_group_grade.avg_group_grade, 2) as avg_group_grade
from
student
    join 
student_group_assignment
    on student.student_id = student_group_assignment.student_id
join 
student_group
    on student_group.group_id = student_group_assignment.group_id
join 
person
    on person.person_id = student.person_id
join 
avg_student_grade
    on avg_student_grade.student_id = student.student_id
join 
avg_group_grade
    on avg_group_grade.group_id = student_group.group_id
where round(avg_student_grade.avg_student_grade, 2) > round(avg_group_grade.avg_group_grade, 2)
order by student_group.group_name, round(avg_student_grade.avg_student_grade, 2) desc, person.first_name || ' ' || person.last_name, student.student_id
