-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
WITH professor_credits AS (
    SELECT prof.professor_id,
           p.first_name || ' ' || p.last_name AS full_name,
           SUM(c.credits) AS total_credits
    FROM professor prof
    JOIN person p ON p.person_id = prof.person_id
    JOIN course_teacher ct ON ct.professor_id = prof.professor_id
    JOIN course c ON c.course_id = ct.course_id
    GROUP BY prof.professor_id,
             p.first_name,
             p.last_name
)
SELECT pc.full_name,
       pc.total_credits,
       ROUND((SELECT AVG(total_credits) FROM professor_credits), 2) AS avg_total_credits
FROM professor_credits pc
ORDER BY pc.total_credits DESC,
         pc.full_name ASC
LIMIT 100;