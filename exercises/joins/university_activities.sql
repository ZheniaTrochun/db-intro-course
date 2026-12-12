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

SELECT p.first_name || ' ' || p.last_name AS full_name, c.course_name, 'запис на курс' AS activity_type
FROM enrolment AS e
JOIN course AS c ON c.course_id = e.course_id
JOIN student AS s ON e.student_id = s.student_id
JOIN person AS p ON p.person_id = s.person_id
WHERE c.course_status = 'active'
UNION ALL
SELECT p.first_name || ' ' || p.last_name AS full_name, c.course_name, 'викладання курсу' AS activity_type
FROM professor AS pr
JOIN person AS p ON pr.person_id = p.person_id
JOIN course_teacher AS ct ON ct.professor_id = pr.professor_id
JOIN course AS c ON ct.course_id = c.course_id
WHERE c.course_status = 'active'
ORDER BY course_name ASC, 3 ASC, full_name ASC;
