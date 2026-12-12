-- Завдання:
--      Вивести список студентів, які мають низькі оцінки (менше 60) разом з інформацією про курс та викладача
--      Очікувані колонки результату:
--          - повне ім'я студента (student_name)
--          - назва групи (group_name)
--          - назва курсу (course_name)
--          - оцінка (grade)
--          - повне ім'я лектора курсу (lecturer_name)
--      Включити тільки записи, де оцінка вже виставлена
--      Включити тільки лекторів (роль 'lecturer' або 'full_ownership')
--      Результат відсортувати за:
--          - оцінкою (зростання), потім за назвою групи, потім за іменем студента, потім за назвою курсу

-- Рішення:

SELECT p.first_name || ' ' || p.last_name AS student_name, g.group_name, c.course_name, e.grade, t.first_name || ' ' || t.last_name AS lecturer_name
FROM enrolment AS e
JOIN student AS s ON s.student_id = e.student_id
JOIN person AS p ON s.person_id = p.person_id
JOIN course AS c ON e.course_id = c.course_id
JOIN student_group_assignment AS a ON a.student_id = s.student_id
JOIN student_group AS g ON a.group_id = g.group_id
JOIN course_teacher AS ct ON ct.course_id = c.course_id
JOIN professor AS pr ON ct.professor_id = pr.professor_id
JOIN person AS t ON t.person_id = pr.person_id
WHERE e.grade IS NOT NULL AND e.grade < 60 AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade ASC, g.group_name ASC, student_name ASC, c.course_name ASC;
