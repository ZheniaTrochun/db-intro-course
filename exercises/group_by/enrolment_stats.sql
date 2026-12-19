-- Завдання:
--      Порахувати статистику записів на курси для кожного року навчання
--      Очікувані колонки результату:
--          - рік навчання (student_year)
--          - кількість курсів (number_of_courses)
--          - кількість записів (number_of_enrolments)
--          - кількість студентів, що вже отримали бали (number_of_students_with_grade)
--      Результат відсортувати за:
--          - роком навчання (зростання)

-- Рішення:
SELECT
    s.course AS student_year,
    COUNT(DISTINCT e.course_id) AS number_of_courses,
    COUNT(*) AS number_of_enrolments,
    COUNT(DISTINCT CASE WHEN e.grade IS NOT NULL THEN e.student_id END) AS number_of_students_with_grade
FROM enrolment e
JOIN student s ON e.student_id = s.student_id
WHERE s.course IS NOT NULL
GROUP BY s.course
ORDER BY student_year ASC;