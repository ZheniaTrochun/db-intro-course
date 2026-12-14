-- Завдання:
--      Вивести список студентів, які мають низькі оцінки (менше 60) разом з інформацією про курс та викладача
--      Очікувані колонки результату:
--          - повне ім'я студента (student_name)
--          - назва групи (group_name)
--          - назва курсу (course_name)
--          - оцінка (grade)
--          - повне ім'я лектора курсу (lecturer_name)
--      Включити тільки записи, де оцінка вже виставлена
--      Включити тільки лекторів (роль 'lecturer' або 'full_ownership')
--      Результат відсортувати за:
--          - оцінкою (зростання), потім за назвою групи, потім за іменем студента, потім за назвою курсу

-- Рішення:
select
  ps.first_name || ' ' || ps.last_name as student_name,
  sg.group_name,
  c.course_name,
  e.grade,
  pl.first_name || ' ' || pl.last_name as lecturer_name
from enrolment e
join student s on e.student_id = s.student_id
join person ps on s.person_id = ps.person_id
join student_group_assignment sga on s.student_id = sga.student_id
join student_group sg on sga.group_id = sg.group_id
join course c on e.course_id = c.course_id
join course_teacher ct on c.course_id = ct.course_id
join professor pr on ct.professor_id = pr.professor_id
join person pl on pr.person_id = pl.person_id
where e.grade is not null
  and e.grade < 60
  and ct.professor_role in ('lecturer', 'full_ownership')
order by e.grade asc, sg.group_name asc, student_name asc, c.course_name asc;
  and e.grade < 60
  and ct.professor_role in ('lecturer', 'full_ownership')
order by e.grade asc, sg.group_name asc, student_name asc, c.course_name asc;