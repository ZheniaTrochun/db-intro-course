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

with students_grade as (
    select course_name, student_id, 
    p.first_name || ' ' || p.last_name as student_full_name, grade as student_grade,
    rank() over (
        partition by course_id 
        order by grade desc, p.first_name || ' ' || p.last_name, student_id
    ) as rank
    from enrolment
        join student using (student_id)
        join person p using (person_id)
        join course c using (course_id)
    where grade is not null
)
select sg.course_name, sg.student_id, sg.student_full_name,
    sg.student_grade as grade, sg.rank
from students_grade sg
where rank <= 5
order by course_name, rank asc, student_full_name, student_id
