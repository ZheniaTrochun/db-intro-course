-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:
SELECT g.group_name,
       COUNT(DISTINCT e.student_id) AS student_count,
       ROUND(AVG(e.grade)::numeric, 2) AS avg_grade
FROM enrolment e
JOIN student s ON s.student_id = e.student_id
JOIN student_group_assignment sga ON sga.student_id = s.student_id
JOIN student_group g ON g.group_id = sga.group_id
WHERE e.grade IS NOT NULL
GROUP BY g.group_id, g.group_name
HAVING AVG(e.grade) > 75
ORDER BY avg_grade DESC, g.group_name;
