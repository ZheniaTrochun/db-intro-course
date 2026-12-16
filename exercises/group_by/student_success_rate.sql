-- Завдання:
--      Порахувати успішність студентів залежно від року навчання
--      Очікувані колонки результату:
--          - рік навчання студентів (student_year)
--          - середній бал за рік (avg_year_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком навчання (зростання)

-- Рішення:
select
    sg.start_year,
    round(avg(e.grade)::numeric, 2) as avg_grade
from student_group sg
join student_group_assignment sga on sg.group_id = sga.group_id
join enrolment e on sga.student_id = e.student_id
where e.grade is not null
group by sg.start_year
order by sg.start_year asc;
