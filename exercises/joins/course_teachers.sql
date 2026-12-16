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
    p.first_name || ' ' || p.last_name as professor_name,
    ct.professor_role as role
from person as p
join professor as pr on p.person_id = pr.person_id
join course_teacher as ct on pr.professor_id = ct.professor_id
join course as c on ct.course_id = c.course_id
where c.course_status = 'active'
order by c.course_name, ct.professor_role;
