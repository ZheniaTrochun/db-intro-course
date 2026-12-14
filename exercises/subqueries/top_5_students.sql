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
select
  ranked.course_name,
  ranked.student_id,
  ranked.student_full_name,
  ranked.grade,
  ranked.rank
from (
  select
    c.course_name,
    s.student_id,
    p.first_name || ' ' || p.last_name as student_full_name,
    e.grade,
    row_number() over (
      partition by c.course_id
      order by e.grade desc, p.first_name || ' ' || p.last_name asc, s.student_id asc
    ) as rank
  from enrolment e
  join course c on e.course_id = c.course_id
  join student s on e.student_id = s.student_id
  join person p on s.person_id = p.person_id
  where e.grade is not null
) ranked
where ranked.rank <= 5
order by
  ranked.course_name asc,
  ranked.rank asc,
  ranked.student_full_name asc,
  ranked.student_id asc;