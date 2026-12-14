-- Завдання:
--      Сформувати єдиний список активностей університету, що поєднує:
--          - записи студентів на курси
--          - призначення викладачів на курси
--      Очікувані колонки результату:
--          - повне ім'я (full_name)
--          - назва курсу (course_name)
--          - тип активності (activity_type) - 'запис на курс' або 'викладання курсу'
--      Включити тільки активні курси (статус 'активний')
--      Результат відсортувати за:
--          - назвою курсу, потім за типом активності, потім за іменем

-- Рішення:

SELECT person.first_name || ' ' || person.last_name AS full_name, course.course_name,'запис на курс' AS activity_type
FROM enrolment
INNER JOIN student ON enrolment.student_id = student.student_id
INNER JOIN person ON student.person_id = person.person_id
INNER JOIN course ON enrolment.course_id = course.course_id
WHERE course.course_status = 'active'
UNION ALL
SELECT person.first_name || ' ' || person.last_name AS full_name, course.course_name, 'викладання курсу' AS activity_type
FROM course_teacher
INNER JOIN professor ON course_teacher.professor_id = professor.professor_id
INNER JOIN person ON professor.person_id = person.person_id
INNER JOIN course ON course_teacher.course_id = course.course_id
WHERE course.course_status = 'active'
ORDER BY course_name, activity_type, full_name;