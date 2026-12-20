-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:
SELECT
    g.group_name,
    COUNT(DISTINCT a.student_id) FILTER (WHERE e.grade IS NOT NULL)
        AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group g
JOIN student_group_assignment a ON g.group_id = a.group_id
LEFT JOIN enrolment e ON a.student_id = e.student_id
GROUP BY g.group_id, g.group_name
HAVING AVG(e.grade) > 75
ORDER BY avg_grade DESC, g.group_name ASC;
