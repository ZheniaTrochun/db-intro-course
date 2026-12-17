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
    student_person.first_name || ' ' || student_person.last_name AS student_name,
    sg.group_name,
    c.course_name,
    e.grade,
    lecturer_person.first_name || ' ' || lecturer_person.last_name AS lecturer_name
FROM enrolment AS e
JOIN student USING (student_id)
JOIN person AS student_person USING (person_id)
JOIN student_group_assignment USING (student_id)
JOIN student_group AS sg USING (group_id)
JOIN course AS c USING (course_id)
JOIN course_teacher AS ct USING (course_id)
JOIN professor AS pr USING (professor_id)
JOIN person AS lecturer_person
    ON lecturer_person.person_id = pr.person_id
WHERE e.grade < 60
    AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade, sg.group_name, student_name, c.course_name;
