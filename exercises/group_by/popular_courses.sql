-- Завдання:
--      Знайти курси, на які записано більше ніж 100 студентів
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - кількість студентів (student_count)
--          - середній бал (avg_grade) - середній бал серед студентів, які вже отримали оцінку - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю студентів (спадання), потім за назвою курсу

-- Рішення:

SELECT course.course_name,
COUNT(enrolment.student_id) AS student_count,
ROUND(AVG(enrolment.grade), 2) AS avg_grade
FROM course
INNER JOIN enrolment ON course.course_id = enrolment.course_id
GROUP BY course.course_id, course.course_name
HAVING COUNT(enrolment.student_id) > 100
ORDER BY student_count DESC, course.course_name;