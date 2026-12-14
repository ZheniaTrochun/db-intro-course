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

with avg_student_grade as (
    select 
        student_id, 
        round(avg(grade), 2) as avg_grade
    from enrolment
    group by student_id
),
avg_group_grade as (
    select
        sg.group_id,
        round(avg(e.grade), 2) as avg_grade
    from enrolment e
        join student_group_assignment sga on sga.student_id = e.student_id
        join student_group sg on sg.group_id = sga.group_id
    group by sg.group_id
)
select 
    s.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    sg.group_name,
    asg.avg_grade as avg_student_grade,
    agg.avg_grade as avg_group_grade
from avg_student_grade asg
    join student s using (student_id)
    join person p using (person_id)
    join student_group_assignment sga using (student_id)
    join student_group sg using (group_id)
    join avg_group_grade agg using (group_id)
where asg.avg_grade > agg.avg_grade
order by sg.group_name, avg_student_grade desc, full_name, s.student_id;