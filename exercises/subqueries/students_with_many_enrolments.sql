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
WITH student_enrolments AS (
    SELECT student.student_id,
           person.first_name || ' ' || person.last_name AS full_name,
           COUNT(enrolment.course_id) AS course_number
    FROM student
    INNER JOIN person ON student.person_id = person.person_id
    LEFT JOIN enrolment ON student.student_id = enrolment.student_id
    GROUP BY student.student_id, person.first_name, person.last_name
)
SELECT student_id,
       full_name,
       course_number,
       (
           SELECT ROUND(AVG(course_number), 2)
           FROM student_enrolments
       ) AS avg_number
FROM student_enrolments
WHERE course_number > (
    SELECT AVG(course_number)
    FROM student_enrolments
)
ORDER BY course_number DESC, full_name, student_id;