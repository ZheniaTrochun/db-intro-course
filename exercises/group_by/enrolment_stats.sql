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

select extract(year from enrolment.created_at) as enrolment_year, 
       count(distinct course.course_id) as number_of_courses,
       count(distinct (enrolment.course_id, enrolment.student_id)) as number_of_enrolments,
       count(enrolment.grade) as number_of_graded_enrolments
from
enrolment 
    join 
course 
    on enrolment.course_id = course.course_id
group by extract(year from enrolment.created_at)
order by extract(year from enrolment.created_at)