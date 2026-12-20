-- Завдання:
--      Порахувати успішність студентів залежно від року вступу їхньої групи
--      Очікувані колонки результату:
--          - рік вступу групи (start_year) - student_group.start_year
--          - середній бал студентів груп цього року вступу (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - роком вступу групи (зростання)

-- Рішення:
SELECT grp.start_year,
       ROUND(AVG(enr.grade), 2) AS avg_grade
FROM enrolment enr
INNER JOIN student st ON st.student_id = enr.student_id
INNER JOIN student_group_assignment ga ON ga.student_id = st.student_id
INNER JOIN student_group grp ON grp.group_id = ga.group_id
WHERE enr.grade IS NOT NULL
GROUP BY grp.start_year
ORDER BY grp.start_year;
