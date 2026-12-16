-- Завдання:
--      Знайти викладачів зі статусом 'викладає', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
select
    p.first_name || ' ' || p.last_name as professor_name,
    prof.job_title
from professor prof
join person p on prof.person_id = p.person_id
left join student_group sg on prof.professor_id = sg.curator_id
where prof.professor_status = 'active'
  and sg.curator_id is null
order by professor_name;
