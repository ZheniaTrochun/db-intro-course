-- Завдання:
--      Сформувати єдиний список активностей університету, що поєднує:
--          - записи студентів на курси
--          - призначення викладачів на курси
--      Очікувані колонки результату:
--          - повне ім'я (full_name)
--          - назва курсу (course_name)
--          - тип активності (activity_type) - 'запис на курс' або 'викладання курсу'
--      Включити тільки активні курси (статус 'active')
--      Результат відсортувати за:
--          - назвою курсу, потім за типом активності, потім за іменем

-- Рішення:

select 
    person.first_name || ' ' || person.last_name as full_name,
    course.course_name as course_name,
    'запис на курс' as activity_type
from
enrolment
    join 
student
    on student.student_id = enrolment.student_id
join 
person
    on person.person_id = student.person_id
join 
course
    on course.course_id = enrolment.course_id
where course.course_status = 'active'
union all
select 
    person.first_name || ' ' || person.last_name as full_name,
    course.course_name as course_name,
    'викладання курсу' as activity_type
from
course_teacher
    join 
professor
    on professor.professor_id = course_teacher.professor_id
join 
person
    on person.person_id = professor.person_id
join 
course
    on course.course_id = course_teacher.course_id
where course.course_status = 'active'
order by course_name, activity_type, full_name
