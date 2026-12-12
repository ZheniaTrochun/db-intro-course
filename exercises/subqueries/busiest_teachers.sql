-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
with professor_credits as(select first_name||' '||last_name as full_name, professor_id, coalesce(sum(credits), 0) as total_credits from professor
join person using(person_id)
left join course_teacher using(professor_id)
left join course using(course_id)
group by professor_id, full_name
order by total_credits desc, full_name)

select full_name, total_credits, round(avg(total_credits)over(), 2) as avg_total_credits from professor_credits
order by total_credits desc, full_name
limit 100;