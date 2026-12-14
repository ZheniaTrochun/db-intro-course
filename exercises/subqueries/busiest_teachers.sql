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
    SELECT professor.professor_id,
        person.first_name || ' ' || person.last_name AS full_name,
        SUM(course.credits) AS total_credits
    FROM professor
    INNER JOIN person ON professor.person_id = person.person_id
    INNER JOIN course_teacher ON professor.professor_id = course_teacher.professor_id
    INNER JOIN course ON course_teacher.course_id = course.course_id
    GROUP BY professor.professor_id, person.first_name, person.last_name
)
SELECT full_name,
       total_credits,
       (
           SELECT ROUND(AVG(total_credits), 2)
           FROM teacher_credits
       ) AS avg_total_credits
FROM teacher_credits
ORDER BY total_credits DESC, full_name
LIMIT 100;