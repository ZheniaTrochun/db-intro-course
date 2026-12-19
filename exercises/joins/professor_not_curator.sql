-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT person.first_name || ' ' || person.last_name AS professor_name,
       professor.job_title
FROM professor
JOIN person USING (person_id)
LEFT JOIN student_group ON student_group.curator_id = professor.professor_id
WHERE professor.professor_status = 'active'
  AND student_group.group_id IS NULL
ORDER BY professor_name;
