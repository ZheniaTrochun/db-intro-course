-- Завдання:
--      Знайти викладачів зі статусом 'active', які не є куратором жодної студентської групи
--      Очікувані колонки результату:
--          - повне ім'я викладача (professor_name)
--          - посада (job_title)
--      Результат відсортувати за:
--          - повним іменем викладача

-- Рішення:
SELECT
    s.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    ROUND(AVG(e.grade), 2) AS avg_student_grade,
    sg.group_name,
    ROUND(AVG(AVG(e.grade)) OVER (PARTITION BY sg.group_id), 2) AS avg_group_grade
FROM student s
JOIN person p ON p.person_id = s.person_id
LEFT JOIN student_group_assignment sga ON sga.student_id = s.student_id
LEFT JOIN student_group sg ON sg.group_id = sga.group_id
LEFT JOIN enrolment e ON e.student_id = s.student_id
GROUP BY s.student_id, p.first_name, p.last_name, sg.group_id, sg.group_name
ORDER BY sg.group_name, full_name, s.student_id;