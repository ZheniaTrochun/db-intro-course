-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
select p.first_name || ' ' || p.last_name as professor_name, job_title from person p
join professor  using(person_id)
left join student_group on(curator_id=professor_id) 
where professor_status='active' and curator_id is null
order by professor_name