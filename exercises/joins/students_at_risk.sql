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
    sg.group_name,
    c.course_name,
    e.grade,
    pp.first_name || ' ' || pp.last_name as lecturer_name
from enrolment e
    inner join student s on s.student_id = e.student_id
    inner join person p on p.person_id = s.person_id
    inner join student_group_assignment sga on sga.student_id = s.student_id
    inner join student_group sg on sg.group_id = sga.group_id
    inner join course c on c.course_id = e.course_id
    inner join course_teacher ct on ct.course_id = c.course_id
    inner join professor pr on pr.professor_id = ct.professor_id
    inner join person pp on pp.person_id = pr.person_id
where e.grade is not null and e.grade < 60
and ct.professor_role in ('lecturer', 'full_ownership')
order by grade, sg.group_name, student_name, c.course_name