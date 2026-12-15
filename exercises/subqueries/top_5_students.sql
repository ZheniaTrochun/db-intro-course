-- Завдання:
--      Знайти топ-5 студентів у кожному курсі за отриманими балами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (student_full_name)
--          - бал (grade)
--          - ранг (rank) - за балом, іменем студента та ідентифікатором студента
--      Результат відсортувати за:
--          - назвою курсу, потім за рангом (зростання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
with ranked_students as (
    select c.course_name, e.student_id,
        p.first_name || ' ' || p.last_name as student_full_name,
        p.first_name, p.last_name, e.grade,
        row_number() over (
            partition by e.course_id
            order by e.grade desc nulls last, p.first_name || ' ' || p.last_name asc, e.student_id asc
        ) as rank
    from enrolment e
    join course c on c.course_id = e.course_id
    join student s on s.student_id = e.student_id
    join person p on p.person_id = s.person_id
    where e.grade is not null
)
select rs.course_name, rs.student_id, rs.student_full_name, rs.grade, rs.rank
from ranked_students rs
where rs.rank <= 5
order by rs.course_name asc, rs.rank asc, rs.student_full_name asc, rs.student_full_name asc, rs.student_id asc;