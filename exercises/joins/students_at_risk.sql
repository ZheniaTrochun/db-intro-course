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
    sg.start_year,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group sg
JOIN student_group_assignment sga ON sga.group_id = sg.group_id
JOIN enrolment e ON e.student_id = sga.student_id
GROUP BY sg.start_year
ORDER BY sg.start_year;