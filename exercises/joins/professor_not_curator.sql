-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT p.first_name || ' ' || p.last_name AS professor_name,
       pf.job_title::text AS job_title
FROM professor pf
         JOIN person p ON p.person_id = pf.person_id
         LEFT JOIN student_group g ON g.curator_id = pf.professor_id
WHERE pf.professor_status = 'active'
  AND g.group_id IS NULL
ORDER BY professor_name;
