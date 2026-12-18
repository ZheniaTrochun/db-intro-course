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
with student_stats as (
    select
        s.student_id,
        concat(p.first_name, ' ', p.last_name) as full_name,
        avg(e_s.grade) as raw_avg_student_grade,
        s_g.group_id,
        s_g.group_name
    from student s
    join person p on s.person_id = p.person_id
    join student_group_assignment s_g_a on s.student_id = s_g_a.student_id
    join student_group s_g on s_g_a.group_id = s_g.group_id
    left join enrolment e_s on e_s.student_id = s.student_id
    group by s.student_id, p.first_name, p.last_name, s_g.group_id, s_g.group_name
)
select
    student_id,
    full_name,
    round(raw_avg_student_grade, 2) as avg_student_grade,
    group_name,
    round(avg(raw_avg_student_grade) over (partition by group_id), 2) as avg_group_grade
from student_stats
order by group_name asc, full_name asc, student_id asc;
