-- Завдання:
--      Знайти курси, на які записано більше ніж 100 студентів
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - кількість студентів (student_count)
--          - середній бал (avg_grade) - середній бал серед студентів, які вже отримали оцінку - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю студентів (спадання), потім за назвою курсу

-- Рішення:

select 
    course.course_name as course_name, 
    count(enrolment.student_id) as student_count, 
    round(avg(enrolment.grade), 2) as avg_grade 
from 
    course
join 
    enrolment 
on course.course_id = enrolment.course_id
group by course.course_name
having count(enrolment.student_id) > 100
order by count(enrolment.student_id) desc, course.course_name