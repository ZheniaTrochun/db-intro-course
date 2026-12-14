-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT g.start_year AS start_year,
        ROUND(AVG(e.grade), 2) AS avg_grade
FROM enrolment e
JOIN student_group_assignment a ON a.student_id = e.student_id
JOIN student_group g ON g.group_id = a.group_id
GROUP BY g.start_year
ORDER BY start_year;