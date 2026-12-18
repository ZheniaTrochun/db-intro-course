-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:

select 
    student_group.start_year as start_year,
    round(avg(enrolment.grade), 2) as avg_grade
from
student_group
    join 
student_group_assignment
    on student_group.group_id = student_group_assignment.group_id
join 
enrolment
    on enrolment.student_id = student_group_assignment.student_id
group by student_group.start_year
order by student_group.start_year
