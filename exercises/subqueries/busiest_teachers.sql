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
    select prof.professor_id, p.first_name || ' ' || p.last_name as full_name, p.first_name, p.last_name,
           sum(c.credits) as total_credits
    from professor prof
    join person p on p.person_id = prof.person_id
    join course_teacher ct on ct.professor_id = prof.professor_id
    join course c on c.course_id = ct.course_id
    group by prof.professor_id, p.first_name, p.last_name
)
select pc.full_name, pc.total_credits,
    round((select avg(total_credits) from professor_credits), 2) as avg_total_credits
from professor_credits pc
order by pc.total_credits desc, pc.full_name asc
limit 100;