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
        course.course_name as course_name,
        student.student_id as student_id,
        person.first_name || ' ' || person.last_name as student_full_name,
        enrolment.grade as grade,
        row_number() over (
            partition by course.course_name
            order by enrolment.grade desc, person.first_name || ' ' || person.last_name, student.student_id
        ) as rank
    from
    enrolment
        join 
    student
        on student.student_id = enrolment.student_id
    join 
    person
        on person.person_id = student.person_id
    join 
    course
        on course.course_id = enrolment.course_id
    where enrolment.grade is not null
)
select 
    ranked_students.course_name as course_name,
    ranked_students.student_id as student_id,
    ranked_students.student_full_name as student_full_name,
    ranked_students.grade as grade,
    ranked_students.rank as rank
from ranked_students
where ranked_students.rank <= 5
order by ranked_students.course_name, ranked_students.rank, ranked_students.student_full_name, ranked_students.student_id
