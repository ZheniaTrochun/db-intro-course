-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:

select g.group_name,
       count(distinct sga.student_id) as student_count,
       round(avg(e.grade), 2) as avg_grade
from student_group g
join student_group_assignment sga on sga.group_id = g.group_id
join enrolment e on e.student_id = sga.student_id
where e.grade is not null
group by g.group_id, g.group_name
having avg(e.grade) > 75
order by avg_grade desc, g.group_name;