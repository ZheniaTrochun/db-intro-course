-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:

SELECT g.start_year, ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group_assignment AS a
JOIN enrolment AS e ON e.student_id = a.student_id
JOIN student_group AS g ON a.group_id = g.group_id
GROUP BY 1
ORDER BY g.start_year ASC;
