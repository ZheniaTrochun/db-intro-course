-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
select start_year, round(avg(grade),2) as avg_grade from student
left join student_group_assignment using(student_id)
left join student_group using(group_id)
left join enrolment using(student_id)
group by start_year
order by start_year