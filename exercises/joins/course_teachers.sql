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
    c.course_name as course_name,
    concat(p.first_name, ' ', p.last_name) as professor_name,
    ct.professor_role as role
from course c
join course_teacher ct on c.course_id = ct.course_id
join professor prof on ct.professor_id = prof.professor_id
join person p on prof.person_id = p.person_id
where c.course_status = 'active'
order by course_name asc, role asc;
