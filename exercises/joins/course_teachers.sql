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
    c.course_name,
    p.first_name || ' ' || p.last_name as professor_name,
    ct.professor_role as role
FROM person p 
JOIN professor pr
    ON p.person_id = pr.person_id
JOIN course_teacher ct
    ON pr.professor_id = ct.professor_id
JOIN course c
    ON ct.course_id = c.course_id
WHERE c.course_status = 'active'
ORDER BY c.course_name, role;