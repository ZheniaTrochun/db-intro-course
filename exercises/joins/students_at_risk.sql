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
    sp.first_name || ' ' || sp.last_name as student_name,
    sg.group_name,
    c.course_name,
    e.grade,
    pp.first_name || ' ' || pp.last_name as lecturer_name
from enrolment e
inner join student s using (student_id)
inner join person sp on s.person_id = sp.person_id
inner join student_group_assignment sga using (student_id)
inner join student_group sg using (group_id)
inner join course c using (course_id)
inner join course_teacher ct using (course_id)
inner join professor pr using (professor_id)
inner join person pp on pr.person_id = pp.person_id
where e.grade < 60
  and ct.professor_role in ('lecturer', 'full_ownership')
order by e.grade, group_name, student_name, course_name;
