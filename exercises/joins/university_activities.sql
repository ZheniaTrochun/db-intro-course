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
SELECT
    sg.group_name,
    COUNT(DISTINCT sga.student_id) FILTER (WHERE e.grade IS NOT NULL) AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group sg
JOIN student_group_assignment sga ON sga.group_id = sg.group_id
JOIN enrolment e ON e.student_id = sga.student_id
GROUP BY sg.group_id, sg.group_name
HAVING AVG(e.grade) > 75
ORDER BY avg_grade DESC, sg.group_name;