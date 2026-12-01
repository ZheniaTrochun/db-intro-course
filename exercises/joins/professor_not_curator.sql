-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT pe.first_name || ' ' || pe.last_name AS professor_name, p.job_title
FROM professor p
JOIN person pe USING (person_id)
LEFT JOIN student_group sg ON p.professor_id = sg.curator_id
WHERE p.professor_status = 'active' AND sg.curator_id IS NULL
ORDER BY professor_name;