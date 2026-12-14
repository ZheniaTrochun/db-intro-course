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
        s.student_id,
        p.first_name || ' ' || p.last_name as full_name,
        count(e.course_id)                 as course_number
    from student s
        join person p using (person_id)
        left join enrolment e using (student_id)
    group by s.student_id, p.person_id
),
avg_courses as (
    select
        avg(course_number) as avg_number
    from student_courses
)
select
    sc.student_id,
    sc.full_name,
    sc.course_number,
    round(ac.avg_number, 2) as avg_number
from student_courses sc
    cross join avg_courses ac
where sc.course_number > ac.avg_number
order by sc.course_number desc, sc.full_name, sc.student_id;

