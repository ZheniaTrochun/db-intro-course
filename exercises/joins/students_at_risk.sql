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

select distinct ps.first_name || ' ' || ps.last_name as student_name, 
    sg.group_name, cohort.cohort_name as course_name, e.grade,
    pp.first_name || ' ' || pp.last_name as lecturer_name
from enrolment e
join student s
    on e.student_id = s.student_id
    and e.grade < 60
join person ps
    using (person_id)
join student_group_assignment sga
    on s.student_id = sga.student_id
join student_group sg
    using (group_id)
join cohort cohort
    using (cohort_id)
join course
    using (course_id)
join course_teacher ct
    on course.course_id = ct.course_id
    and ct.professor_role in ('lecturer', 'full_ownership')
join professor
    using (professor_id)
join person pp
    on professor.person_id = pp.person_id
order by e.grade ASC, sg.group_name, student_name, course_name
