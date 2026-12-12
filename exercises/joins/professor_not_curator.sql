-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:

SELECT p.first_name || ' ' || p.last_name AS professor_name, pr.job_title
FROM professor AS pr
JOIN person AS p ON p.person_id = pr.person_id
LEFT OUTER JOIN student_group AS g ON pr.professor_id = g.curator_id
WHERE pr.professor_status = 'active' AND g.group_id IS NULL
ORDER BY professor_name ASC;
