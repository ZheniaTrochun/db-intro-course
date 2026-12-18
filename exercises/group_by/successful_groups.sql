-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:
select group_name, count(distinct(student_id)) as student_count, round(avg(grade),2) as avg_grade from student_group sg
left join student_group_assignment using(group_id)
left join enrolment using(student_id)
where grade is not null
group by group_id, group_name
having avg(grade)>75
order by avg_grade desc, sg.group_name