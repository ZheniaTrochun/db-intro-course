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
    select person.first_name || ' ' || person.last_name as full_name,
        sum(c.credits) as total_credits
    from professor
    join person using (person_id)
    join course_teacher using (professor_id)
    join course c using (course_id)
    group by professor.professor_id, person.person_id
)
select full_name, total_credits,
    (
        select round(avg(total_credits), 2) from professor_credits
    ) as avg_total_credits
from professor_credits pr
order by total_credits desc, full_name
limit 100
