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
    p.first_name || ' ' || p.last_name AS full_name,
    c.name AS course_name,
    'запис на курс' AS activity_type
FROM enrolment e
INNER JOIN student s ON s.student_id = e.student_id
INNER JOIN person p ON p.person_id = s.person_id
INNER JOIN course c ON c.course_id = e.course_id
WHERE c.status = 'активний'

UNION ALL

SELECT
    p.first_name || ' ' || p.last_name AS full_name,
    c.name AS course_name,
    'викладання курсу' AS activity_type
FROM course_teacher ct
INNER JOIN professor prof ON prof.professor_id = ct.professor_id
INNER JOIN person p ON p.person_id = prof.person_id
INNER JOIN course c ON c.course_id = ct.course_id
WHERE c.status = 'активний'

ORDER BY course_name ASC, activity_type ASC, full_name ASC;
