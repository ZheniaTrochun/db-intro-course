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
    SELECT
        pr.professor_id,
        p.first_name || ' ' || p.last_name AS full_name,
        COALESCE(SUM(c.credits), 0) AS total_credits
    FROM professor pr
    JOIN person p ON p.person_id = pr.person_id
    LEFT JOIN course_teacher ct ON ct.professor_id = pr.professor_id
    LEFT JOIN course c ON c.course_id = ct.course_id
    GROUP BY pr.professor_id, p.first_name, p.last_name
)
SELECT
    full_name,
    total_credits,
    ROUND(AVG(total_credits::numeric) OVER (), 2) AS avg_total_credits
FROM professor_credits
ORDER BY total_credits DESC, full_name ASC
LIMIT 100;