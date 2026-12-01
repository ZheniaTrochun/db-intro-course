-- Завдання:
--      Сформувати єдиний список активностей університету, що поєднує:
--          - записи студентів на курси
--          - призначення викладачів на курси
--      Очікувані колонки результату:
--          - повне ім'я (full_name)
--          - назва курсу (course_name)
--          - тип активності (activity_type) - 'запис на курс' або 'викладання курсу'
--      Включити тільки активні курси (статус 'active')
--      Результат відсортувати за:
--          - назвою курсу, потім за типом активності, потім за іменем

-- Рішення:
SELECT
    per.first_name || ' ' || per.last_name AS full_name,
    c.course_name,
    'запис на курс' AS activity_type
FROM student s
JOIN person per ON s.person_id = per.person_id
JOIN enrolment e ON s.student_id = e.student_id
JOIN course c ON e.course_id = c.course_id
WHERE c.course_status = 'active'

UNION ALL

SELECT
    per.first_name || ' ' || per.last_name AS full_name,
    c.course_name,
    'викладання курсу' AS activity_type
FROM professor p
JOIN person per ON p.person_id = per.person_id
JOIN course_teacher ct ON p.professor_id = ct.professor_id
JOIN course c ON ct.course_id = c.course_id
WHERE c.course_status = 'active'

ORDER BY course_name, activity_type, full_name;