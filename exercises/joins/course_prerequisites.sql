-- Завдання:
--      Сформувати список усіх курсів разом з їхніми пре-реквізитами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - назва пре-реквізиту (prerequisite_name)
--      Включити усі курси, навіть ті, що не мають пре-реквізитів
--      Результат відсортувати за:
--          - назвою курсу, потім за назвою пре-реквізиту

-- Рішення:
SELECT
    EXTRACT(YEAR FROM created_at)::INT AS enrolment_year,
    COUNT(DISTINCT course_id) AS number_of_courses,
    COUNT(*) AS number_of_enrolments,
    COUNT(grade) AS number_of_graded_enrolments
FROM enrolment
GROUP BY EXTRACT(YEAR FROM created_at)::INT
ORDER BY enrolment_year ASC;