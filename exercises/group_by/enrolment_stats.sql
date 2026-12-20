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
select
    extract(year from e.created_at)::int as enrolment_year,
    count(distinct e.course_id) as number_of_courses,
    count(*) as number_of_enrolments,
    count(e.grade) as number_of_graded_enrolments
from enrolment e
group by enrolment_year
order by enrolment_year asc;
