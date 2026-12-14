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

SELECT 
SUBSTRING(CAST(created_at AS TEXT), 1, 4)::int AS enrolment_year,
COUNT(DISTINCT course_id) AS number_of_courses,
COUNT(*) AS number_of_enrolments,
COUNT(*) FILTER (WHERE grade IS NOT NULL) AS number_of_graded_enrolments

FROM enrolment

GROUP BY enrolment_year
ORDER BY enrolment_year ASC;