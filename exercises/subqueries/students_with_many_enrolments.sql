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
    select s.student_id,
           p.first_name || ' ' || p.last_name as full_name,
           count(e.course_id)                 as course_number
    from student s
    join person p         on p.person_id = s.person_id
    left join enrolment e on e.student_id = s.student_id
    group by s.student_id, p.first_name, p.last_name
),
with_avg as (
    select sc.*,
           avg(course_number) over () as avg_number
    from student_courses sc
)
select student_id,
       full_name,
       course_number,
       round(avg_number, 2) as avg_number
from with_avg
where course_number > avg_number
order by course_number desc,
         full_name,
         student_id;
