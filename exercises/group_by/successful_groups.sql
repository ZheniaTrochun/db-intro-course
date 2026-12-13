-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:
WITH student_avg AS (
    SELECT student_id, AVG(grade) AS avg_grade
    FROM enrolment
    GROUP BY student_id
)
SELECT g.group_name,
       COUNT(sga.student_id) AS student_count,
       ROUND(AVG(sa.avg_grade), 2) AS avg_grade
FROM student_group g
JOIN student_group_assignment sga ON sga.group_id = g.group_id
LEFT JOIN student_avg sa ON sa.student_id = sga.student_id
GROUP BY g.group_id, g.group_name
HAVING AVG(sa.avg_grade) > 75
ORDER BY avg_grade DESC, g.group_name;
