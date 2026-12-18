-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:

select 
    student_group.group_name as group_name,
    count(distinct student_group_assignment.student_id) as student_count,
    round(avg(enrolment.grade), 2) as avg_grade
from
student_group
    join 
student_group_assignment
    on student_group.group_id = student_group_assignment.group_id
join 
enrolment
    on enrolment.student_id = student_group_assignment.student_id
where enrolment.grade is not null
group by student_group.group_id, student_group.group_name
having avg(enrolment.grade) > 75
order by avg_grade desc, student_group.group_name
