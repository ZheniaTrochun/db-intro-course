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
SELECT p.first_name || ' ' || p.last_name AS student_name, sg.group_name,
       c.course_name, e.grade, pers.first_name || ' ' || pers.last_name AS lecturer_name
FROM student s
         LEFT JOIN person p ON p.person_id = s.person_id
         LEFT JOIN student_group_assignment sga ON sga.student_id = s.student_id
         LEFT JOIN student_group sg ON sg.group_id = sga.group_id
         LEFT JOIN enrolment e ON e.student_id = s.student_id
         LEFT JOIN course c ON c.course_id = e.course_id
         LEFT JOIN course_teacher ct ON ct.course_id = c.course_id
         LEFT JOIN professor prof ON prof.professor_id = ct.professor_id
         LEFT JOIN person pers ON pers.person_id = prof.person_id
WHERE e.grade < 60 AND e.grade IS NOT NULL AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade ASC, sg.group_name, student_name, c.course_name;
