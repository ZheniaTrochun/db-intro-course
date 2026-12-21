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
SELECT
    p.first_name || ' ' || p.last_name AS student_name,
    g.group_name,
    c.course_name,
    e.grade,
    lp.first_name || ' ' || lp.last_name AS lecturer_name
FROM enrolment e
JOIN student s ON e.student_id = s.student_id
JOIN person p ON s.person_id = p.person_id
JOIN student_group_assignment a ON s.student_id = a.student_id
JOIN student_group g ON a.group_id = g.group_id
JOIN course c ON e.course_id = c.course_id
JOIN course_teacher ct ON c.course_id = ct.course_id
JOIN professor pr ON ct.professor_id = pr.professor_id
JOIN person lp ON pr.person_id = lp.person_id
WHERE e.grade < 60
    AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade, g.group_name, student_name, c.course_name;
