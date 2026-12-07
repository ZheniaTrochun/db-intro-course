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
    sg.group_name AS group_name,
    c.course_name AS course_name,
    e.grade AS grade,
    lp.first_name || ' ' || lp.last_name AS lecturer_name
FROM enrolment e
INNER JOIN student s ON e.student_id = s.student_id
INNER JOIN person sp ON s.person_id = sp.person_id
INNER JOIN student_group_assignment sga ON s.student_id = sga.student_id
INNER JOIN student_group sg ON sga.group_id = sg.group_id
INNER JOIN course c ON e.course_id = c.course_id
INNER JOIN course_teacher ct ON c.course_id = ct.course_id
INNER JOIN professor prof ON ct.professor_id = prof.professor_id
INNER JOIN person lp ON prof.person_id = lp.person_id
WHERE e.grade IS NOT NULL
  AND e.grade < 60
  AND ct.professor_role IN ('lecturer', 'full_ownership')
ORDER BY e.grade ASC, group_name, student_name, course_name;