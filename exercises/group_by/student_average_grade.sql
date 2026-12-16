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
with student_avg as (
    select
        s.student_id,
        p.first_name || ' ' || p.last_name as full_name,
        s.group_id,
        avg(e.grade) as raw_student_avg
    from student as s
    inner join person as p on s.person_id = p.person_id
    left join enrolment as e on s.student_id = e.student_id
    group by s.student_id, p.first_name, p.last_name
)
select
    sa.student_id,
    sa.full_name,
    round(sa.raw_student_avg, 2) as avg_student_grade,
    sg.name as group_name,
    round(avg(sa.raw_student_avg) over (partition by sa.group_id), 2) as avg_group_grade
from student_avg as sa
left join student_group as sg on sa.group_id = sg.group_id
order by group_name, full_name
