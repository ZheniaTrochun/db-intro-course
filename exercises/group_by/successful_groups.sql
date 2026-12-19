-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:
SELECT student_group.group_name,
       COUNT(DISTINCT student_id) AS student_count,
       ROUND(AVG(enrolment.grade), 2) AS avg_grade
FROM student_group
JOIN student_group_assignment USING (group_id)
JOIN enrolment USING (student_id)
WHERE enrolment.grade IS NOT NULL
GROUP BY student_group.group_id
HAVING AVG(enrolment.grade) > 75
ORDER BY avg_grade DESC, group_name;
