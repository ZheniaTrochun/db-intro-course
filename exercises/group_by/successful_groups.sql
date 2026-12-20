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
    g.start_year,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group g
JOIN student_group_assignment a ON g.group_id = a.group_id
JOIN enrolment e ON a.student_id = e.student_id
GROUP BY g.start_year
ORDER BY g.start_year ASC;
