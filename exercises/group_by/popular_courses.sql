-- Завдання:
--      Знайти курси, на які записано більше ніж 100 студентів
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - кількість студентів (student_count)
--          - середній бал (avg_grade) - середній бал серед студентів, які вже отримали оцінку - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю студентів (спадання), потім за назвою курсу

-- Рішення:
SELECT cr.course_name,
       COUNT(enr.student_id) AS student_count,
       ROUND(AVG(enr.grade), 2) AS avg_grade
FROM course cr
INNER JOIN enrolment enr ON enr.course_id = cr.course_id
GROUP BY cr.course_id, cr.course_name
HAVING COUNT(enr.student_id) > 100
ORDER BY student_count DESC, cr.course_name;
