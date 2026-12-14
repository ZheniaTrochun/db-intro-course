-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT g.start_year,
       ROUND(AVG(e.grade)::numeric, 2) AS avg_grade
FROM enrolment e
JOIN student s ON s.student_id = e.student_id
JOIN student_group_assignment sga ON sga.student_id = s.student_id
JOIN student_group g ON g.group_id = sga.group_id
GROUP BY g.start_year
ORDER BY g.start_year;
