-- Завдання:
--      Знайти всіх студентів, які записані на більше курсів ніж в середньому
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - кількість курсів студента (course_number)
--          - середня кількість курсів серед усіх студентів (avg_number) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю курсів студента (спадання), потім за іменем студента, потім за ідентифікатор студента

-- Рішення:
WITH enrolled_counts AS (
    SELECT st.student_id,
           CONCAT(per.first_name, ' ', per.last_name) AS full_name,
           COUNT(enr.course_id) AS course_number
    FROM student st
    INNER JOIN person per ON per.person_id = st.person_id
    LEFT JOIN enrolment enr ON enr.student_id = st.student_id
    GROUP BY st.student_id, per.first_name, per.last_name
),
global_avg AS (
    SELECT AVG(course_number) AS avg_number
    FROM enrolled_counts
)
SELECT ec.student_id,
       ec.full_name,
       ec.course_number,
       ROUND(ga.avg_number, 2) AS avg_number
FROM enrolled_counts ec
CROSS JOIN global_avg ga
WHERE ec.course_number > ga.avg_number
ORDER BY ec.course_number DESC, ec.full_name, ec.student_id;
