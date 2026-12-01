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
SELECT p1.first_name || ' ' || p1.last_name AS student_name, sg.group_name, c.course_name, e.grade, p2.first_name || ' ' || p2.last_name AS lecturer_name
FROM enrolment e
JOIN student s USING (student_id)
JOIN person p1 ON s.person_id = p1.person_id
JOIN student_group_assignment sga USING (student_id)
JOIN student_group sg USING (group_id)
JOIN course c USING (course_id) 
JOIN course_teacher ct USING (course_id)
JOIN professor pr USING (professor_id)
JOIN person p2 ON pr.person_id = p2.person_id
WHERE e.grade < 60 AND e.grade IS NOT NULL AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade ASC, sg.group_name, student_name, c.course_name;

-- X_X