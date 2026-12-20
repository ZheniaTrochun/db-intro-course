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
SELECT CAST(DATE_PART('year', enr.created_at) AS INTEGER) AS enrolment_year,
       COUNT(DISTINCT enr.course_id) AS number_of_courses,
       COUNT(*) AS number_of_enrolments,
       COUNT(enr.grade) AS number_of_graded_enrolments
FROM enrolment enr
GROUP BY DATE_PART('year', enr.created_at)
ORDER BY enrolment_year;
