-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT
    pe.first_name || ' ' || pe.last_name AS professor_name,
    p.job_title
FROM professor AS p
JOIN person AS pe
    ON p.person_id = pe.person_id
LEFT JOIN student_group AS sg
    ON p.professor_id = sg.curator_id
WHERE p.professor_status = 'active'
  AND sg.group_id IS NULL
ORDER BY professor_name;