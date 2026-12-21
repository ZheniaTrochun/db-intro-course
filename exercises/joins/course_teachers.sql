-- Завдання:
--      Вивести список усіх активних курсів разом з іменами їхніх викладачів та їхніми ролями
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - повне ім'я викладача (professor_name)
--          - роль викладача на курсі (role)
--      Включити тільки курси зі статусом 'active'
--      Результат відсортувати за:
--          - назвою курсу, потім за роллю викладача

-- Рішення:

select 
    course.course_name as course_name,
    person.first_name || ' ' || person.last_name as professor_name,
    course_teacher.professor_role as role
from
course
    join 
course_teacher
    on course.course_id = course_teacher.course_id
    join 
professor
    on professor.professor_id = course_teacher.professor_id
    join 
person
    on person.person_id = professor.person_id
where course.course_status = 'active'
order by course.course_name, course_teacher.professor_role
