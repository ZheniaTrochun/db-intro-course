-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:

with prof_credits as (
    select 
        pr.professor_id,
        sum(c.credits) as total_credits
    from course c
        join course_teacher ct using (course_id)
        join professor pr using (professor_id)
    group by pr.professor_id 
)

select 
    p.first_name || ' ' || p.last_name as full_name,
    pc.total_credits,
    round(avg(pc.total_credits) over(), 2) as avg_total_credits
from prof_credits pc
    join professor pr using (professor_id)
    join person p using (person_id)
order by pc.total_credits desc, full_name
limit 100;