-- Завдання:
--      Для кожного студента знайти його середній бал у порівнянні з середнім балом по групі
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - назва групи (group_name)
--          - середній бал по групі (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - за назвою групи, потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
with student_grades as (
    select s.student_id, p.first_name || ' ' || p.last_name as full_name,
        sg.group_id, sg.group_name, avg(e.grade) as avg_student_grade
    from student s
    join person p on p.person_id = s.person_id
    join student_group_assignment sga on sga.student_id = s.student_id
    join student_group sg on sg.group_id = sga.group_id
    join enrolment e on e.student_id = s.student_id
    group by s.student_id, p.first_name, p.last_name,sg.group_id, sg.group_name
),
group_grades as (
    select group_id, avg(avg_student_grade) as avg_group_grade
    from student_grades
    group by group_id
)
select st.student_id, st.full_name,
    round(st.avg_student_grade, 2) as avg_student_grade,
    st.group_name,
    round(gg.avg_group_grade, 2) as avg_group_grade
from student_grades st
join group_grades gg on gg.group_id = st.group_id
order by st.group_name, st.full_name, st.student_id;
