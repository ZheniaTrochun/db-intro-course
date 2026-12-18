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
    select ct.professor_id, sum(c.credits) as total_credits
    from course_teacher ct
    join course c on c.course_id = ct.course_id
    group by ct.professor_id
)
select p.first_name || ' ' || p.last_name as full_name,
       tc.total_credits,
       (select round(avg(total_credits), 2) from teacher_credits) as avg_total_credits
from teacher_credits tc
join professor pr on pr.professor_id = tc.professor_id
join person p on p.person_id = pr.person_id
order by tc.total_credits desc, full_name
limit 100;
