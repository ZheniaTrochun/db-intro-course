-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:

WITH teacher_credits AS (
    SELECT
        prof.professor_id,
        p.first_name || ' ' || p.last_name AS full_name,
        COALESCE(SUM(c.credits), 0)        AS total_credits
    FROM professor prof
        INNER JOIN person p ON p.person_id = prof.person_id
        LEFT JOIN course_teacher ct ON ct.professor_id = prof.professor_id
        LEFT JOIN course c ON c.course_id = ct.course_id
    GROUP BY
        prof.professor_id,
        p.first_name,
        p.last_name
)
SELECT
    full_name,
    total_credits,
    ROUND(
        (SELECT AVG(total_credits) FROM teacher_credits WHERE total_credits > 0),
        2
    ) AS avg_total_credits
FROM teacher_credits
WHERE total_credits > 0
ORDER BY
    total_credits DESC,
    full_name ASC
LIMIT 100;