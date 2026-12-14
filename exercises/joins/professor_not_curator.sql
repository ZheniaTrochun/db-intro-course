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
    pr.job_title
from professor pr
join person p on p.person_id = pr.person_id
where pr.professor_status = 'active'
  and not exists (
      select 1
      from student_group g
      where g.curator_id = pr.professor_id
  )
order by professor_name;