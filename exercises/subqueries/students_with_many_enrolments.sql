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
WITH student_courses as (
    SELECT
        student_id,
        COUNT(course_id) as course_number
    FROM enrolment
    GROUP BY student_id
),
average_courses as (
    SELECT
        AVG(course_number) as avg_number
    FROM student_courses
)
SELECT
    sc.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    sc.course_number,
    ROUND(ac.avg_number, 2) as avg_number
FROM person p
JOIN student s
    ON p.person_id = s.person_id
JOIN student_courses sc
    ON s.student_id = sc.student_id
CROSS JOIN average_courses ac
WHERE sc.course_number > ac.avg_number
ORDER BY sc.course_number DESC, full_name, sc.student_id