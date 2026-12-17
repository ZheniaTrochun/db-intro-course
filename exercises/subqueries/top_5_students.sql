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
                s.student_id,
                ps.first_name || ' ' || ps.last_name as student_full_name,
                e.grade,
                row_number() over (partition by c.course_id
                order by e.grade desc, ps.first_name || ' ' || ps.last_name, s.student_id) as rank
         from enrolment e
             join course c on c.course_id = e.course_id
             join student s on s.student_id = e.student_id
             join person ps on ps.person_id = s.person_id
         where e.grade is not null
     ) t
where rank <= 5
order by course_name, rank, student_full_name, student_id;