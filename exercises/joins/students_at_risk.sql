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
    sp.first_name || ' ' || sp.last_name AS student_name,
    sg.group_name,
    c.course_name,
    e.grade,
    pp.first_name || ' ' || pp.last_name AS lecturer_name
FROM enrolment e
INNER JOIN student s USING (student_id)
INNER JOIN person sp ON s.person_id = sp.person_id
INNER JOIN student_group_assignment sga USING (student_id)
INNER JOIN student_group sg USING (group_id)
INNER JOIN course c USING (course_id)
INNER JOIN course_teacher ct USING (course_id)
INNER JOIN professor pr USING (professor_id)
INNER JOIN person pp ON pr.person_id = pp.person_id
WHERE e.grade < 60
    AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade, group_name, student_name, course_name;