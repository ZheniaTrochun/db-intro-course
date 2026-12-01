-- Завдання:
--      Порахувати успішність студентів залежно від року навчання
--      Очікувані колонки результату:
--          - рік навчання студентів (student_year)
--          - середній бал за рік (avg_year_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком навчання (зростання)

-- Рішення:
select 
    e.start_year as student_year,
    round(avg(e.grade), 2) as avg_year_grade
from student as s
left join enrolment as e on e.student_id = s.student_id
group by e.start_year
order by student_year