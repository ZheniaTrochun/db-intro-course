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
    concat(p.first_name, ' ', p.last_name) as full_name,
    c.course_name as course_name,
    case
        when e.student_id is not null then 'запис на курс'
        else 'викладання курсу'
    end as activity_type
from enrolment e
full outer join course_teacher ct on false
left join student s on e.student_id = s.student_id
left join professor prof on ct.professor_id = prof.professor_id
join person p on p.person_id = coalesce(s.person_id, prof.person_id)
join course c on c.course_id = coalesce(e.course_id, ct.course_id)
where c.course_status = 'active'
order by course_name asc, activity_type asc, full_name asc;
