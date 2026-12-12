-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:

select p.first_name || ' ' || p.last_name as professor_name,
    prof.job_title
from professor prof
join person p on p.person_id = prof.person_id
left join student_group sg on sg.curator_id = prof.professor_id
where prof.professor_status = 'active'
and sg.group_id is null
order by professor_name;
