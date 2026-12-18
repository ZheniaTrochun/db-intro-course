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
    EXTRACT(YEAR FROM e.enrolment_date)::int AS student_year,
    COUNT(DISTINCT e.course_id) AS number_of_courses,
    COUNT(*) AS number_of_enrolments,
    COUNT(e.grade) AS number_of_students_with_grade
FROM enrolment e
GROUP BY student_year
ORDER BY student_year ASC;
