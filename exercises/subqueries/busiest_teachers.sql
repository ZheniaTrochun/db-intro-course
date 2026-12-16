-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
WITH teacher_credits as (
    SELECT
        ct.professor_id,
        SUM(c.credits) as total_credits
    FROM course_teacher ct
    JOIN course c
        ON ct.course_id = c.course_id
    GROUP BY ct.professor_id
),
average_credits as (
    SELECT
        AVG(total_credits) as avg_total_credits
    FROM teacher_credits
)
SELECT 
    p.first_name || ' ' || p.last_name as full_name,
    tc.total_credits,
    ROUND(ac.avg_total_credits, 2) as avg_total_credits
FROM person p
JOIN professor pr
    ON p.person_id = pr.person_id
JOIN teacher_credits tc
    ON pr.professor_id = tc.professor_id
CROSS JOIN average_credits ac
ORDER BY tc.total_credits DESC, full_name
LIMIT 100;