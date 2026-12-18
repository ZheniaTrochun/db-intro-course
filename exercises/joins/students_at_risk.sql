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
    student_person.first_name || ' ' || student_person.last_name as student_name,
    student_group.group_name as group_name,
    course.course_name as course_name,
    enrolment.grade as grade,
    lecturer_person.first_name || ' ' || lecturer_person.last_name as lecturer_name
from
enrolment
    join 
student
    on student.student_id = enrolment.student_id
join 
person as student_person
    on student_person.person_id = student.person_id
join 
student_group_assignment
    on student_group_assignment.student_id = student.student_id
join 
student_group
    on student_group.group_id = student_group_assignment.group_id
join 
course
    on course.course_id = enrolment.course_id
join 
course_teacher
    on course_teacher.course_id = course.course_id
join 
professor
    on professor.professor_id = course_teacher.professor_id
join 
person as lecturer_person
    on lecturer_person.person_id = professor.person_id
where enrolment.grade is not null
and enrolment.grade < 60
and course_teacher.professor_role in ('lecturer', 'full_ownership')
order by enrolment.grade, student_group.group_name, student_person.first_name || ' ' || student_person.last_name, course.course_name
