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
select e.start_year as student_year, 
count(distinct e.course_id) as number_of_courses,
count(*) as number_of_enrolments, 
count(distinct s.student_id) as number_of_students_with_grade
from student as s
inner join enrolment as e on e.student_id = s.student_id
group by (student_year)
order by student_year asc