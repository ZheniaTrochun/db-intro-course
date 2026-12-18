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
select sp.first_name || ' ' || sp.last_name as student_name,
       sg.group_name,
       c.course_name,
       e.grade,
       lp.first_name || ' ' || lp.last_name as lecturer_name
from enrolment e
join student s on s.student_id = e.student_id
join person sp on sp.person_id = s.person_id
join student_group_assignment sga on sga.student_id = s.student_id
join student_group sg on sg.group_id = sga.group_id
join course c on c.course_id = e.course_id
join course_teacher ct on ct.course_id = c.course_id
join professor pr on pr.professor_id = ct.professor_id
join person lp on lp.person_id = pr.person_id
where e.grade < 60
  and e.grade is not null
  and ct.professor_role in ('lecturer', 'full_ownership')
order by e.grade, sg.group_name, student_name, c.course_name;
