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
select course_name, student_id, student_full_name, grade, rank
from (
    select c.course_name,
           e.student_id,
           p.first_name || ' ' || p.last_name as student_full_name,
           e.grade,
           rank() over (partition by c.course_id order by e.grade desc, p.first_name || ' ' || p.last_name, e.student_id) as rank
    from enrolment e
    join course c using (course_id)
    join student s using (student_id)
    join person p using (person_id)
    where e.grade is not null
) as ranked
where rank <= 5
order by course_name, rank, student_full_name, student_id;
