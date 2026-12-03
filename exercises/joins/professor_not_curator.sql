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
pr.job as job
from professor as pr
inner join person as p on pr.person_id = p.person_id
left join student_group as sg on pr.professor_id = sg.curator_id
where pr.status = 'викладає' and sg.group_id is null
order by professor_name