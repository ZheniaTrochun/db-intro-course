-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT first_name || ' ' || last_name AS professor_name, job_title
FROM professor pr
JOIN person p ON pr.person_id = p.person_id
LEFT JOIN student_group sg ON professor_id  = sg.curator_id
WHERE pr.professor_status = 'active'
AND sg.curator_id IS NULL
ORDER BY professor_name