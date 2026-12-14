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
    date_part('year', e.created_at)::int AS enrolment_year,
    COUNT(DISTINCT e.course_id) AS number_of_courses,
    COUNT(e.student_id) AS number_of_enrolments,
    COUNT(*) FILTER (WHERE e.grade IS NOT NULL) AS number_of_graded_enrolments
FROM enrolment e
GROUP BY 1
ORDER BY 1;