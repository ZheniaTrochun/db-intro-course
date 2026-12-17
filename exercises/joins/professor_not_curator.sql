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
    pr.job_title
FROM professor pr
JOIN person p ON p.person_id = pr.person_id
WHERE pr.professor_status = 'active'
AND pr.professor_id NOT IN (
    SELECT DISTINCT curator.professor_id
    FROM student_group sg
    JOIN professor curator ON sg.curator_id = curator.professor_id
)
ORDER BY professor_name;