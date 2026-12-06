-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT
    p.first_name || ' ' || p.last_name AS professor_name,
    prof.job_title AS job_title
FROM professor prof
INNER JOIN person p ON prof.person_id = p.person_id
LEFT JOIN student_group sg ON prof.professor_id = sg.curator_id
WHERE prof.professor_status = 'active'
  AND sg.group_id IS NULL
ORDER BY professor_name;