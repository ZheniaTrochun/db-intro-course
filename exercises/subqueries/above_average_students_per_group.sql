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
    select e.student_id, avg(e.grade) as avg_student_grade
    from enrolment e
    where e.grade is not null
    group by e.student_id
),
    group_avg as(
        select sga.group_id, avg(e.grade) as avg_group_grade
        from student_group_assignment sga
        join enrolment e on e.student_id = sga.student_id
        where e.grade is not null
        group by sga.group_id
    )
select s.student_id, p.first_name || ' ' || p.last_name AS full_name, sg.group_name,
    ROUND(sa.avg_student_grade, 2) AS avg_student_grade,
    ROUND(ga.avg_group_grade, 2) AS avg_group_grade
from student s
join person p on p.person_id = s.person_id
join student_group_assignment sga on sga.student_id = s.student_id and sga.assignment_status = 'active'
join student_group sg on sg.group_id = sga.group_id
join student_avg sa on sa.student_id = s.student_id
join group_avg ga on ga.group_id = sg.group_id
where sa.avg_student_grade > ga.avg_group_grade
order by sg.group_name asc, sa.avg_student_grade desc, p.first_name asc, p.last_name asc, s.student_id asc;

