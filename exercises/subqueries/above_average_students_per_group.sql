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
        s.student_id,
        concat(p.first_name, ' ', p.last_name) as full_name,
        sg.group_id,
        sg.group_name,
        round(avg(e.grade), 2) as avg_student_grade
    from student s
    join person p on s.person_id = p.person_id
    join student_group_assignment sga on s.student_id = sga.student_id
    join student_group sg on sga.group_id = sg.group_id
    join enrolment e on s.student_id = e.student_id
    where e.grade is not null
    group by s.student_id, p.first_name, p.last_name, sg.group_id, sg.group_name
),
group_avg as (
    select
        sga.group_id,
        round(avg(e.grade), 2) as avg_group_grade
    from student_group_assignment sga
    join enrolment e on sga.student_id = e.student_id
    where e.grade is not null
    group by sga.group_id
)
select
    sa.student_id as student_id,
    sa.full_name as full_name,
    sa.group_name as group_name,
    sa.avg_student_grade as avg_student_grade,
    ga.avg_group_grade as avg_group_grade
from student_avg sa
join group_avg ga on sa.group_id = ga.group_id
where sa.avg_student_grade > ga.avg_group_grade
order by
    sa.group_name asc,
    sa.avg_student_grade desc,
    sa.full_name asc,
    sa.student_id asc;
