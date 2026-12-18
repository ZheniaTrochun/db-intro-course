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
    sp.first_name || ' ' || sp.last_name AS full_name,
    c.course_name,
    U&'\0437\0430\043F\0438\0441 \043D\0430 \043A\0443\0440\0441' AS activity_type
FROM enrolment e
JOIN student s
    ON s.student_id = e.student_id
JOIN person sp
    ON sp.person_id = s.person_id
JOIN course c
    ON c.course_id = e.course_id
WHERE c.course_status = 'active'

UNION ALL

SELECT
    pp.first_name || ' ' || pp.last_name AS full_name,
    c.course_name,
    U&'\0432\0438\043A\043B\0430\0434\0430\043D\043D\044F \043A\0443\0440\0441\0443' AS activity_type
FROM course_teacher ct
JOIN professor pr
    ON pr.professor_id = ct.professor_id
JOIN person pp
    ON pp.person_id = pr.person_id
JOIN course c
    ON c.course_id = ct.course_id
WHERE c.course_status = 'active'

ORDER BY
    course_name ASC,
    activity_type ASC,
    full_name ASC;