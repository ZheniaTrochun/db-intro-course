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
    SELECT pr.professor_id,
           p.first_name || ' ' || p.last_name AS full_name,
           COALESCE(SUM(c.credits), 0) AS total_credits
    FROM professor AS pr
    JOIN person AS p ON p.person_id = pr.person_id
    LEFT JOIN course_teacher AS ct ON ct.professor_id = pr.professor_id
    LEFT JOIN course AS c ON c.course_id = ct.course_id
    GROUP BY pr.professor_id, p.first_name, p.last_name
)
SELECT full_name,
       total_credits,
       (SELECT ROUND(AVG(total_credits), 2)
        FROM professor_credits
        WHERE total_credits > 0) AS avg_total_credits
FROM professor_credits
WHERE total_credits > 0
ORDER BY total_credits DESC, full_name
LIMIT 100;
