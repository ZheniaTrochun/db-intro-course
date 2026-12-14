-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
WITH teacher_totals AS (
    SELECT ct.professor_id, SUM(c.credits) AS total_credits
    FROM course_teacher AS ct
    JOIN course AS c USING (course_id)
    GROUP BY ct.professor_id
), overall AS (
    SELECT ROUND(AVG(total_credits), 2) AS avg_total_credits
    FROM teacher_totals
)
SELECT p.first_name || ' ' || p.last_name AS full_name,
       totals.total_credits,
       overall.avg_total_credits
FROM teacher_totals AS totals
JOIN professor AS pr USING (professor_id)
JOIN person AS p USING (person_id)
CROSS JOIN overall
ORDER BY totals.total_credits DESC, full_name
LIMIT 100;
