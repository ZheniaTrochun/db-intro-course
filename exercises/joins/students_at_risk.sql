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
    p.first_name || ' ' || p.last_name as student_name,
    sg.group_name as group_name,
    c.course_name as course_name,
    e.grade as grade,
    lp.first_name || ' ' || lp.last_name as lecturer_name
from person as p
join student as s on p.person_id = s.person_id
join student_group_assignment as sga on s.student_id = sga.student_id
join student_group as sg on sga.group_id = sg.group_id
join enrolment as e on s.student_id = e.student_id
join course as c on e.course_id = c.course_id
join course_teacher as ct on c.course_id = ct.course_id
join professor as pr on ct.professor_id = pr.professor_id
join person as lp on pr.person_id = lp.person_id
where e.grade < 60 and e.enrolment_status = 'finished' and (ct.professor_role = 'lecturer' or ct.professor_role = 'full_ownership')
order by e.grade, sg.group_name, student_name, c.course_name;
