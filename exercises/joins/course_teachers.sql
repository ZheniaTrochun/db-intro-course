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
SELECT cr.course_name,
       CONCAT(per.first_name, ' ', per.last_name) AS professor_name,
       ct.professor_role AS role
FROM course cr
INNER JOIN course_teacher ct ON ct.course_id = cr.course_id
INNER JOIN professor prof ON prof.professor_id = ct.professor_id
INNER JOIN person per ON per.person_id = prof.person_id
WHERE cr.course_status = 'active'
ORDER BY cr.course_name, role;
