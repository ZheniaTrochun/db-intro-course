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
    p.first_name || ' ' || p.last_name as full_name,
    c.course_name,
    'запис на курс' as activity_type
from enrolment e
    inner join student s on s.student_id = e.student_id
    inner join person p on p.person_id = s.person_id
    inner join course c on c.course_id = e.course_id
where c.course_status = 'active'

union all

select
    p.first_name || ' ' || p.last_name as full_name,
    c.course_name,
    'викладання курсу' as activity_type
from professor pr
    inner join person p on p.person_id = pr.person_id
    inner join course_teacher ct on pr.professor_id = ct.professor_id
    inner join course c on ct.course_id = c.course_id
where c.course_status = 'active'

order by course_name, activity_type, full_name;