-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
select 
    e.start_year as student_year,
    round(avg(e.grade), 2) as avg_year_grade
from student as s
left join enrolment as e on e.student_id = s.student_id
group by e.start_year
order by student_year