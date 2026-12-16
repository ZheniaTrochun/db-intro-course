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

with student_avg as (
    select
        student_id,
        round(avg(grade), 2) as avg_student_grade
    from enrolment
    where grade is not null
    group by student_id
),
group_avg as (
    select 
        sga.group_id,
        round(avg(e.grade), 2) as avg_group_grade
    from student_group_assignment sga
    join enrolment e
        on sga.student_id = e.student_id
    where e.grade is not null
    group by sga.group_id
)
select
    sa.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    sg.group_name,
    round(sa.avg_student_grade, 2) as avg_student_grade,
    round(ga.avg_group_grade, 2) as avg_group_grade
from person p
join student s
    on p.person_id = s.person_id
join student_avg sa
    on s.student_id = sa.student_id
join student_group_assignment sga
    on sa.student_id = sga.student_id
join student_group sg
    on sga.group_id = sg.group_id
join group_avg ga
    on sg.group_id = ga.group_id
where round(sa.avg_student_grade, 2) > round(ga.avg_group_grade, 2)
order by sg.group_name, avg_student_grade desc, full_name, sa.student_id;