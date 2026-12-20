-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:
SELECT grp.group_name,
       COUNT(DISTINCT st.student_id) AS student_count,
       ROUND(AVG(enr.grade), 2) AS avg_grade
FROM student_group grp
INNER JOIN student_group_assignment ga ON ga.group_id = grp.group_id
INNER JOIN student st ON st.student_id = ga.student_id
INNER JOIN enrolment enr ON enr.student_id = st.student_id
WHERE enr.grade IS NOT NULL
GROUP BY grp.group_id, grp.group_name
HAVING AVG(enr.grade) > 75
ORDER BY avg_grade DESC, grp.group_name;
