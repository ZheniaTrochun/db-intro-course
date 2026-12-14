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

SELECT CAST(EXTRACT(YEAR FROM enrolment.created_at) AS INTEGER) AS enrolment_year,
COUNT(DISTINCT enrolment.course_id) AS number_of_courses,
COUNT(*) AS number_of_enrolments,
COUNT(enrolment.grade) AS number_of_graded_enrolments
FROM enrolment
GROUP BY CAST(EXTRACT(YEAR FROM enrolment.created_at) AS INTEGER)
ORDER BY enrolment_year ASC;