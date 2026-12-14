-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
select
    g.start_year,
    round(avg(e.grade), 2) as avg_grade
from student_group g
join student_group_assignment sga on sga.group_id = g.group_id
join enrolment e on e.student_id = sga.student_id
group by g.start_year
order by g.start_year asc;