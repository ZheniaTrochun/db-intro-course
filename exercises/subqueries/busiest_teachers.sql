-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
with teacher_credits as (
    select
        prof.professor_id,
        p.first_name || ' ' || p.last_name as full_name,
        coalesce(sum(c.credits), 0) as total_credits
    from professor prof
    join person p on prof.person_id = p.person_id
    left join course_teacher ct on prof.professor_id = ct.professor_id
    left join course c on ct.course_id = c.course_id
    group by prof.professor_id, full_name
)
select
    full_name,
    total_credits,
    round((select avg(total_credits) from teacher_credits where total_credits > 0)::numeric, 2) as avg_total_credits
from teacher_credits
where total_credits > 0
order by total_credits desc, full_name
limit 100;
