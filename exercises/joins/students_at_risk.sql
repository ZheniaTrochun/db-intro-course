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
sg.group_name as group_name,
c.course_name as course_name,
e.grade as grade,
pt.first_name || ' ' || pt.last_name as lecturer_name
from enrolment as e
inner join student as s on e.student_id = s.student_id
inner join student_group_assignment as sga on sga.student_id = s.student_id
inner join student_group as sg on sg.group_id = sga.group_id
inner join course as c on c.course_id = e.course_id
inner join course_teacher as ct on ct.course_id = c.course_id
inner join professor as pr on  pr.professor_id = ct.professor_id
inner join person as ps on ps.person_id = s.person_id
inner join person as pt on pt.person_id = pr.person_id
where e.grade is not null and e.grade < 60 and ct.professor_role = 'lecturer'
order by grade asc, group_name, student_name, course_name