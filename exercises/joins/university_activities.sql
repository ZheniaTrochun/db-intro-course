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
select p.first_name ||' '|| p.last_name as full_name, course_name, 'запис на курс' AS activity_type from student
join enrolment using (student_id)
join course using (course_id)
join person p using(person_id)
where course_status = 'active'

union all

select p.first_name ||' '|| p.last_name as full_name, course_name, 'викладання курсу' from professor
join course_teacher using(professor_id)
join course using (course_id)
join person p using(person_id)
where course_status = 'active'
order by course_name, activity_type, full_name