-- Завдання:
--      Вивести список студентів, які мають низькі оцінки (менше 60) разом з інформацією про курс та викладача
--      Очікувані колонки результату:
--          - повне ім'я студента (student_name)
--          - назва групи (group_name)
--          - назва курсу (course_name)
--          - оцінка (grade)
--          - повне ім'я лектора курсу (lecturer_name)
--      Включити тільки записи, де оцінка вже виставлена
--      Включити тільки лекторів
--      Результат відсортувати за:
--          - оцінкою (зростання), потім за назвою групи, потім за іменем студента, потім за назвою курсу

-- Рішення:
select
    p.first_name || ' ' || p.last_name as student_name,
    sg.group_name,
    c.course_name,
    e.grade,
    pers.first_name || ' ' || pers.last_name as lecturer_name
from enrolment e
join student s on e.student_id = s.student_id
join person p on s.person_id = p.person_id
join course c on e.course_id = c.course_id
left join student_group_assignment sga on s.student_id = sga.student_id
left join student_group sg on sga.group_id = sg.group_id
join course_teacher ct on c.course_id = ct.course_id
join professor prof on ct.professor_id = prof.professor_id
join person pers on prof.person_id = pers.person_id
where e.grade is not null
  and e.grade < 60
  and ct.professor_role in ('lecturer', 'full_ownership')
order by e.grade asc, sg.group_name, student_name, c.course_name;
