-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:

select 
    person.first_name || ' ' || person.last_name as professor_name,
    professor.job_title as job_title
from
professor
    join 
person
    on person.person_id = professor.person_id
where professor.professor_status = 'active'
and professor.professor_id not in (
    select student_group.curator_id from student_group
)
order by person.first_name || ' ' || person.last_name
