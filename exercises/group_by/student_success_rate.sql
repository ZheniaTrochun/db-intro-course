-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT
    e.start_year AS student_year,
    ROUND(AVG(e.grade), 2) AS avg_year_grade
FROM enrolment e
WHERE e.grade IS NOT NULL
GROUP BY e.start_year
ORDER BY student_year ASC;