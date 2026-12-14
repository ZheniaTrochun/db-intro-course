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
        pr.professor_id,
        p.first_name || ' ' || p.last_name as full_name,
        sum(c.credits)                     as total_credits
    from professor pr
        join person p using (person_id)
        join course_teacher ct using (professor_id)
        join course c using (course_id)
    group by pr.professor_id, p.person_id
)
select
    tc.full_name,
    tc.total_credits,
    round((select avg(total_credits) from teacher_credits), 2) as avg_total_credits
from teacher_credits tc
order by tc.total_credits desc, tc.full_name
limit 100;

