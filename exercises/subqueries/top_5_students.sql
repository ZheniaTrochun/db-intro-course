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
    select
        c.course_name,
        s.student_id,
        p.first_name || ' ' || p.last_name as student_full_name,
        e.grade,
        row_number() over (
            partition by c.course_id
            order by e.grade desc, p.first_name || ' ' || p.last_name, s.student_id
        ) as rank
    from enrolment e
    inner join course c using (course_id)
    inner join student s using (student_id)
    inner join person p using (person_id)
    where e.grade is not null
)
select
    course_name,
    student_id,
    student_full_name,
    grade,
    rank
from ranked_students
where rank <= 5
order by course_name, rank, student_full_name, student_id;
