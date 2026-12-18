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
with student_grades as (
    select s.student_id, p.first_name || ' ' || p.last_name as full_name,
        sg.group_id, sg.group_name,
        avg(e.grade) as avg_student_grade
    from student s
    join person p on p.person_id = s.person_id
    join student_group_assignment sga on sga.student_id = s.student_id
    join student_group sg on sg.group_id = sga.group_id
    join enrolment e on e.student_id = s.student_id
    group by s.student_id, p.first_name, p.last_name, sg.group_id, sg.group_name
),
group_grades as (
    select sg.group_id, avg(e.grade) as avg_group_grade
    from student_group sg
    join student_group_assignment sga on sga.group_id = sg.group_id
    join enrolment e on e.student_id = sga.student_id
    group by sg.group_id
)
select st.student_id, st.full_name, st.group_name,
    round(st.avg_student_grade, 2) as avg_student_grade,
    round(gg.avg_group_grade, 2) as avg_group_grade
from student_grades st
join group_grades gg on gg.group_id = st.group_id
where round(st.avg_student_grade, 2) > round(gg.avg_group_grade, 2)
order by st.group_name, round(st.avg_student_grade,2) desc, st.full_name, st.student_id;
