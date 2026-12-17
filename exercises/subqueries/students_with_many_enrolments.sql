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
WITH course_counts AS (
    SELECT
        student_id,
        COUNT(*) AS course_number,
        AVG(COUNT(*)) OVER () AS average_courses
    FROM enrolment
    GROUP BY student_id
)
SELECT
    cc.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    cc.course_number,
    ROUND(cc.average_courses, 2) AS avg_number
FROM course_counts AS cc
JOIN student USING (student_id)
JOIN person AS p USING (person_id)
WHERE cc.course_number > cc.average_courses
ORDER BY cc.course_number DESC, full_name, cc.student_id;
