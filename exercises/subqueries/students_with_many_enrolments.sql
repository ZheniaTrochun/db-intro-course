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

with students_course as (
    select student_id, count(course_id) as course_number,
        round(avg(count(course_id)) over (), 2) as avg_number
    from enrolment
    group by student_id
)
select sc.student_id, p.first_name || ' ' || p.last_name as full_name,
    sc.course_number, sc.avg_number
from students_course sc
    join student using (student_id)
    join person p using (person_id)
where sc.course_number > sc.avg_number
order by sc.course_number desc, full_name, student_id
