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
    c.course_name,
CASE WHEN e.student_id IS NOT NULL THEN 'запис на курс' ELSE 'викладання курсу' END AS activity_type
FROM enrolment e
FULL JOIN course_teacher ct ON FALSE
LEFT JOIN student s ON e.student_id = s.student_id
LEFT JOIN professor pr ON ct.professor_id = pr.professor_id
JOIN person p ON p.person_id = COALESCE(s.person_id, pr.person_id)
JOIN course c ON c.course_id = COALESCE(e.course_id, ct.course_id)
WHERE c.course_status = 'active'
ORDER BY course_name, activity_type, full_name;