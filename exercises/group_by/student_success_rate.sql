-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT student_group.start_year, ROUND(AVG(enrolment.grade), 2) AS avg_grade
FROM student_group
INNER JOIN student_group_assignment ON student_group.group_id = student_group_assignment.group_id
INNER JOIN enrolment ON student_group_assignment.student_id = enrolment.student_id
GROUP BY student_group.start_year
ORDER BY student_group.start_year ASC;