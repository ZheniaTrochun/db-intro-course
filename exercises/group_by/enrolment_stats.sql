-- Завдання:
--      Порахувати статистику записів на курси для кожного року запису на курс
--      Очікувані колонки результату:
--          - рік запису на курс (enrolment_year) - рік з enrolment.created_at
--          - кількість курсів (number_of_courses)
--          - кількість записів (number_of_enrolments)
--          - кількість записів з виставленою оцінкою (number_of_graded_enrolments)
--      Результат відсортувати за:
--          - роком запису на курс (зростання)

-- Рішення:

SELECT CAST(EXTRACT(YEAR FROM enrolment.created_at) AS INTEGER) AS enrolment_year,
COUNT(DISTINCT enrolment.course_id) AS number_of_courses,
COUNT(*) AS number_of_enrolments,
COUNT(enrolment.grade) AS number_of_graded_enrolments
FROM enrolment
GROUP BY CAST(EXTRACT(YEAR FROM enrolment.created_at) AS INTEGER)
ORDER BY enrolment_year ASC;