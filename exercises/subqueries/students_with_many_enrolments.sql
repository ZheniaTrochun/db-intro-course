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
    select
        student_id,
        COUNT(*) as course_number
    from enrolment e
    group by e.student_id
),

student_stats as (
    select
        student_id,
        course_number,
        round(avg(course_number) over (), 2) as avg_number
    from student_courses
)

select 
    s.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    sc.course_number,
    ss.avg_number
from student_courses sc
    join student_stats ss using (student_id)
    join student s using (student_id)
    join person p using (person_id)
where sc.course_number > ss.avg_number
order by course_number desc, full_name, s.student_id;