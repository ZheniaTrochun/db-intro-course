-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:

select pr.first_name || ' ' || pr.last_name as professor_name, p.job_title
from professor p
    join person pr on pr.person_id = p.person_id
where p.professor_status = 'active'
  and p.professor_id not in (select curator_id from student_group)
order by professor_name;