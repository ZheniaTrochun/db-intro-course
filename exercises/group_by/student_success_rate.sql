-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT
    g.start_year,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group g
JOIN student_group_assignment sga ON sga.group_id = g.group_id
JOIN enrolment e ON e.student_id = sga.student_id AND e.grade IS NOT NULL
GROUP BY g.start_year
ORDER BY g.start_year ASC;