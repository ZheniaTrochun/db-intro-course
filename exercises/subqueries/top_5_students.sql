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
with ranked_course as (
select
c.course_name as course_name,
s.student_id as student_id,
p.first_name || ' ' || p.last_name as student_full_name,
e.grade as grade,
row_number() over (partition by c.course_id order by e.grade desc nulls last, 
p.first_name || ' ' || p.last_name, s.student_id) as course_rank
from enrolment as e
inner join student as s on s.student_id = e.student_id
inner join person as p on p.person_id = s.person_id
inner join course as c on c.course_id = e.course_id
)
select
course_name,
student_id,
student_full_name,
grade,
course_rank as rank
from ranked_course
where course_rank <= 5
order by course_name, course_rank asc, student_full_name, student_id