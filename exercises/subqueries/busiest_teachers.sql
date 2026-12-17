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
FROM course_teacher AS ct
JOIN course AS c USING (course_id)
JOIN professor AS pr USING (professor_id)
JOIN person AS p USING (person_id)
GROUP BY pr.professor_id, p.person_id
ORDER BY total_credits DESC, full_name
LIMIT 100;
