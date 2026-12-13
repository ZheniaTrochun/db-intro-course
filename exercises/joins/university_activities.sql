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
WITH student_avg AS (
    SELECT s.student_id,
           p.first_name || ' ' || p.last_name AS full_name,
           AVG(e.grade) AS avg_grade
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, p.first_name, p.last_name
)
SELECT sa.student_id,
       sa.full_name,
       ROUND(sa.avg_grade, 2) AS avg_student_grade,
       g.group_name,
       ROUND(AVG(sa.avg_grade) OVER (PARTITION BY g.group_id), 2) AS avg_group_grade
FROM student_avg sa
JOIN student_group_assignment sga ON sga.student_id = sa.student_id
JOIN student_group g ON g.group_id = sga.group_id
ORDER BY g.group_name, sa.full_name, sa.student_id;
