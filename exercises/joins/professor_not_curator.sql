-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT p.first_name || ' ' || p.last_name AS professor_name,
       pr.job_title
FROM professor pr
JOIN person p ON p.person_id = pr.person_id
WHERE pr.professor_status = 'active'
  AND pr.professor_id NOT IN (
      SELECT curator_id
      FROM student_group
      WHERE curator_id IS NOT NULL
  )
ORDER BY professor_name;