-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:

select sg.start_year,
    round(avg(e.grade), 2) as avg_grade
from student s
    join student_group_assignment
        using (student_id)
    join student_group sg
        using (group_id)
    join enrolment e
        on e.student_id = s.student_id
group by start_year
order by start_year ASC
