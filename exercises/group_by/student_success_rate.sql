-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT student_group.start_year,
       ROUND(AVG(enrolment.grade), 2) AS avg_grade
FROM student_group
JOIN student_group_assignment USING (group_id)
JOIN enrolment USING (student_id)
GROUP BY student_group.start_year
ORDER BY student_group.start_year;
