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
SELECT first_name || ' ' || last_name AS professor_name, job_title
FROM professor pr
JOIN person p ON pr.person_id = p.person_id
LEFT JOIN student_group sg ON professor_id  = sg.curator_id
WHERE pr.professor_status = 'active'
AND sg.curator_id IS NULL
ORDER BY professor_name
