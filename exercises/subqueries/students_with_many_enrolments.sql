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
WITH student_courses AS (
    SELECT 
        s.student_id,
        CONCAT(p.first_name, ' ', p.last_name) AS full_name,
        COUNT(e.course_id) AS course_number
    FROM student s
    JOIN person p 
        ON s.person_id = p.person_id
    LEFT JOIN enrolment e 
        ON s.student_id = e.student_id
    GROUP BY 
        s.student_id,
        p.first_name,
        p.last_name
),
with_avg AS (
    SELECT 
        student_id,
        full_name,
        course_number,
        AVG(course_number) OVER () AS avg_raw
    FROM student_courses
)
SELECT 
    student_id,
    full_name,
    course_number,
    ROUND(avg_raw, 2) AS avg_number
FROM with_avg
WHERE course_number > avg_raw
ORDER BY 
    course_number DESC,
    full_name ASC,
    student_id ASC;

