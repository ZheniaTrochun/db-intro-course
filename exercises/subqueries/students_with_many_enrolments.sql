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
select
    s.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    stats.course_number,
    round(stats.avg_number, 2) as avg_number
from (
    select
        s.student_id,
        count(e.course_id) as course_number,
        avg(count(e.course_id)) over () as avg_number
    from student s
        left join enrolment e on e.student_id = s.student_id
    group by s.student_id
) as stats
    join student s on s.student_id = stats.student_id
    join person p on p.person_id = s.person_id
where stats.course_number > stats.avg_number
order by stats.course_number desc, full_name, s.student_id;