-- database: :memory:
-- Завдання:
--      Знайти студентів, чий середній бал перевищує середній бал їхньої групи
--      Використати два CTE: один для середнього балу студента, інший для середнього балу групи
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - назва групи (group_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - середній бал групи (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - назвою групи, потім за середнім балом студента (спадання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:

with 
avg_students_grade as (
    select e.student_id,
        round(avg(e.grade), 2) as avg_student_grade
    from enrolment e
    group by e.student_id
),
avg_groups_grade as (
    select sg.group_id, sg.group_name,
        round(avg(e.grade), 2) as avg_group_grade
    from student_group sg
        join student_group_assignment using (group_id)
        join enrolment e using (student_id)
    group by sg.group_id
)

select s.student_id, p.first_name || ' ' || p.last_name as full_name,
    agg.group_name, asg.avg_student_grade, agg.avg_group_grade
from student s
    join person p using (person_id)
    join student_group_assignment sga using (student_id)
    join avg_students_grade asg using (student_id)
    join avg_groups_grade agg on agg.group_id = sga.group_id
where avg_student_grade > avg_group_grade
order by group_name, avg_student_grade desc, full_name, student_id
