-- Завдання:
--      Знайти топ-100 викладачів, що мають найбільшу кількість кредитів
--      Очікувані колонки результату:
--          - повне ім'я викладача (full_name)
--          - загальна кількість кредитів (total_credits)
--          - середня кількість кредитів серед усіх викладачів (avg_total_credits) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю кредитів (спадання), потім за ім'ям

-- Рішення:
WITH teaching_load AS (
    SELECT professor_id, SUM(credits) AS total_credits
    FROM course_teacher
    JOIN course USING (course_id)
    GROUP BY professor_id
)
SELECT person.first_name || ' ' || person.last_name AS full_name,
       teaching_load.total_credits,
       ROUND(AVG(teaching_load.total_credits) OVER (), 2) AS avg_total_credits
FROM teaching_load
JOIN professor USING (professor_id)
JOIN person USING (person_id)
ORDER BY total_credits DESC, full_name
LIMIT 100;
