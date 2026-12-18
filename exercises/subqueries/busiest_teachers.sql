-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:

with professor_credits as (
    select 
        professor.professor_id as professor_id,
        sum(course.credits) as total_credits
    from
    professor
        join 
    course_teacher
        on course_teacher.professor_id = professor.professor_id
    join 
    course
        on course.course_id = course_teacher.course_id
    group by professor.professor_id
)
select 
    person.first_name || ' ' || person.last_name as full_name,
    professor_credits.total_credits as total_credits,
    round((select avg(total_credits) from professor_credits), 2) as avg_total_credits
from
professor
    join 
person
    on person.person_id = professor.person_id
join 
professor_credits
    on professor_credits.professor_id = professor.professor_id
order by professor_credits.total_credits desc, person.first_name || ' ' || person.last_name
limit 100
