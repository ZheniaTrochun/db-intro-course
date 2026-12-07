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
    sg.group_name,
    count(distinct e.student_id) filter (where e.grade is not null) as student_count,
    round(avg(e.grade), 2) as avg_grade
from enrolment e
inner join student_group_assignment sga on sga.student_id = e.student_id
inner join student_group sg on sga.group_id = sg.group_id
group by sg.group_id
having avg(e.grade) > 75
order by avg_grade desc, sg.group_name;