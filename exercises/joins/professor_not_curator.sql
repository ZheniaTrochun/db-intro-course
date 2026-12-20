-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT CONCAT(per.first_name, ' ', per.last_name) AS professor_name,
       prof.job_title
FROM professor prof
INNER JOIN person per ON per.person_id = prof.person_id
LEFT JOIN student_group grp ON grp.curator_id = prof.professor_id
WHERE prof.professor_status = 'active'
  AND grp.group_id IS NULL
ORDER BY professor_name;
