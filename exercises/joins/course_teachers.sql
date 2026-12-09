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
select c.course_name,
       p.first_name || ' ' || p.last_name as professor_name,
       ct.professor_role as role
from course c
join course_teacher ct on ct.course_id = c.course_id
join professor pr on pr.professor_id = ct.professor_id
join person p on p.person_id = pr.person_id
where c.course_status = 'active'
order by c.course_name, ct.professor_role;
