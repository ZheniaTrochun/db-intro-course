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
SELECT sp.first_name || ' ' || sp.last_name AS student_name,
       g.group_name,
       c.course_name,
       e.grade,
       pp.first_name || ' ' || pp.last_name AS lecturer_name
FROM enrolment AS e
JOIN student AS s USING (student_id)
JOIN person AS sp ON sp.person_id = s.person_id
JOIN student_group_assignment AS a ON a.student_id = s.student_id
JOIN student_group AS g USING (group_id)
JOIN course AS c ON c.course_id = e.course_id
JOIN course_teacher AS ct ON ct.course_id = c.course_id
JOIN professor AS pr USING (professor_id)
JOIN person AS pp ON pp.person_id = pr.person_id
WHERE e.grade < 60
  AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade, g.group_name, student_name, c.course_name;
