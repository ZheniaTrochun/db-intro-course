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
SELECT CONCAT(per.first_name, ' ', per.last_name) AS full_name,
       cr.course_name,
       'запис на курс' AS activity_type
FROM enrolment enr
INNER JOIN course cr ON cr.course_id = enr.course_id
INNER JOIN student st ON st.student_id = enr.student_id
INNER JOIN person per ON per.person_id = st.person_id
WHERE cr.course_status = 'active'

UNION ALL

SELECT CONCAT(per.first_name, ' ', per.last_name) AS full_name,
       cr.course_name,
       'викладання курсу' AS activity_type
FROM course_teacher ct
INNER JOIN course cr ON cr.course_id = ct.course_id
INNER JOIN professor prof ON prof.professor_id = ct.professor_id
INNER JOIN person per ON per.person_id = prof.person_id
WHERE cr.course_status = 'active'

ORDER BY course_name, activity_type, full_name;
