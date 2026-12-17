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
SELECT
    c.course_name AS course_name,
    per.first_name || ' ' || per.last_name AS professor_name,
    ct.professor_role AS role
FROM course c 
LEFT JOIN course_teacher ct ON c.course_id = ct.course_id
LEFT JOIN professor pro ON ct.professor_id = pro.professor_id
LEFT JOIN person per ON pro.person_id = per.person_id
WHERE c.course_status = 'active'
ORDER BY c.course_name, ct.professor_role;