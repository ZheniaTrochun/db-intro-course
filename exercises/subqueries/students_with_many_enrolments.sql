-- Завдання:
--      Знайти всіх студентів, які записані на більше курсів ніж в середньому
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - кількість курсів студента (course_number)
--          - середня кількість курсів серед усіх студентів (avg_number) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - кількістю курсів студента (спадання), потім за іменем студента, потім за ідентифікатор студента

-- Рішення:

with student_courses as (
    select student_id, count(*) as course_number
    from enrolment
    group by student_id
)
select s.student_id,
       ps.first_name || ' ' || ps.last_name as full_name,
       sc.course_number,
       (select round(avg(course_number), 2) from student_courses) as avg_number
from student_courses sc
    join student s on s.student_id = sc.student_id
    join person ps on ps.person_id = s.person_id
where sc.course_number > (select avg(course_number) from student_courses)
order by sc.course_number desc, full_name, s.student_id;