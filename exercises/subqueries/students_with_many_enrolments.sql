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
        count(course_id) as course_number
    from enrolment
    group by student_id
),
average_courses as (
    select
        avg(course_number) as avg_number
    from student_courses
)
select
    sc.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    sc.course_number,
    round(ac.avg_number, 2) as avg_number
from person p
join student s
    on p.person_id = s.person_id
join student_courses sc
    on s.student_id = sc.student_id
cross join average_courses ac
where sc.course_number > ac.avg_number
order by sc.course_number desc, full_name, sc.student_id;
