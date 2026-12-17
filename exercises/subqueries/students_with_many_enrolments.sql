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
WITH student_courses AS (SELECT e.student_id,
                                COUNT(*) AS course_number
                         FROM enrolment e
                         GROUP BY e.student_id)
SELECT sc.student_id,
       p.first_name || ' ' || p.last_name                                   AS full_name,
       sc.course_number,
       (SELECT ROUND(AVG(course_number), 2) FROM student_courses) AS avg_number
FROM student_courses sc
         JOIN student s ON s.student_id = sc.student_id
         JOIN person p ON p.person_id = s.person_id
WHERE sc.course_number > (SELECT AVG(course_number) FROM student_courses)
ORDER BY sc.course_number DESC, full_name, sc.student_id;
