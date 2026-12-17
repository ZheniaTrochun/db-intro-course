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
    select p.professor_id,
           pr.first_name || ' ' || pr.last_name as full_name,
           sum(c.credits) as total_credits
    from professor p
        join person pr on pr.person_id = p.person_id
        join course_teacher ct on ct.professor_id = p.professor_id
        join course c on c.course_id = ct.course_id
    group by p.professor_id, pr.first_name, pr.last_name
)
select full_name,
       total_credits,
       (select round(avg(total_credits), 2) from teacher_credits) as avg_total_credits
from teacher_credits
order by total_credits desc, full_name
    limit 100;