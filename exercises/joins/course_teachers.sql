-- Завдання:
--      Вивести список усіх активних курсів разом з іменами їхніх викладачів та їхніми ролями
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - повне ім'я викладача (professor_name)
--          - роль викладача на курсі (role)
--      Включити тільки курси зі статусом 'активний'
--      Результат відсортувати за:
--          - назвою курсу, потім за роллю викладача

-- Рішення:
SELECT
    c.course_name,
    COUNT(*) AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM course c
JOIN enrolment e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_name
HAVING COUNT(*) > 100
ORDER BY student_count DESC, c.course_name;