-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:

select person.first_name || ' ' || person.last_name as professor_name,
    professor.job_title
from professor
left join student_group st
    on professor.professor_id = st.curator_id
join person
    on professor.person_id = person.person_id
where professor_status = 'active'
    and st.curator_id is null
order by professor_name
