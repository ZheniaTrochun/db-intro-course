SELECT
    EXTRACT(YEAR FROM created_at) as enrolment_year,
    COUNT(DISTINCT course_id) as number_of_courses,
    COUNT(*) as number_of_enrolments,
    COUNT(grade) as number_of_graded_enrolments
FROM enrolment
GROUP BY EXTRACT(YEAR FROM created_at)
ORDER BY enrolment_year ASC;