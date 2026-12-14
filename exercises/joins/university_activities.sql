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
SELECT p.first_name || ' ' || p.last_name AS full_name,
       c.course_name,
       'запис на курс' AS activity_type
FROM enrolment AS e
JOIN course AS c USING (course_id)
JOIN student AS s USING (student_id)
JOIN person AS p USING (person_id)
WHERE c.course_status = 'active'

UNION ALL

SELECT p.first_name || ' ' || p.last_name,
       c.course_name,
       'викладання курсу'
FROM course_teacher AS ct
JOIN course AS c USING (course_id)
JOIN professor AS pr USING (professor_id)
JOIN person AS p USING (person_id)
WHERE c.course_status = 'active'
ORDER BY course_name, activity_type, full_name;
