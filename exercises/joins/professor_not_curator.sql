-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:

select 
    p.first_name || ' ' || p.last_name as professor_name,
    pr.job_title as job_title
from person as p
join professor as pr on p.person_id = pr.person_id
left join student_group as sg on sg.curator_id = pr.professor_id
where pr.professor_status = 'active' and sg.group_id is null
order by professor_name;

