-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
SELECT
    p.first_name || ' ' || p.last_name AS full_name,
    SUM(c.credits) AS total_credits,
    ROUND(AVG(SUM(c.credits)) OVER (), 2) AS avg_total_credits
FROM professor AS pr
JOIN person AS p
    ON p.person_id = pr.person_id
JOIN course_teacher AS ct
    ON ct.professor_id = pr.professor_id
JOIN course AS c
    ON c.course_id = ct.course_id
GROUP BY pr.professor_id, p.first_name, p.last_name
ORDER BY total_credits DESC, full_name
LIMIT 100;