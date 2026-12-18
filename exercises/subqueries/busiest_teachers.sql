-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
select
p.first_name || ' ' || p.last_name as full_name,
sum(coalesce(c.credits, 0)) as total_credits,
round(avg(sum(coalesce(c.credits, 0))) over (), 2) as avg_total_credits
from course_teacher as ct
right join professor as pr on ct.professor_id = pr.professor_id
inner join person as p on pr.person_id = p.person_id
inner join course as c on ct.course_id = c.course_id
group by pr.professor_id, p.first_name, p.last_name
order by total_credits desc, full_name
limit 100