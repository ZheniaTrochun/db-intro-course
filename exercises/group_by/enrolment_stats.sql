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
select extract(year from created_at) as enrolment_year,
       count(distinct course_id) as number_of_courses,
       count(*) as number_of_enrolments,
       count(grade) as number_of_graded_enrolments
from enrolment
group by enrolment_year
order by enrolment_year;
