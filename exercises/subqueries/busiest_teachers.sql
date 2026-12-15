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
        pr.professor_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sum(c.credits) AS total_credits
    FROM professor pr
    INNER JOIN person p USING (person_id)
    INNER JOIN course_teacher ct USING (professor_id)
    INNER JOIN course c USING (course_id)
    GROUP BY pr.professor_id, p.first_name, p.last_name
)
SELECT
    full_name,
    total_credits,
    round((SELECT avg(total_credits) FROM teacher_credits)::numeric, 2) AS avg_total_credits
FROM teacher_credits
ORDER BY total_credits DESC, full_name
LIMIT 100;