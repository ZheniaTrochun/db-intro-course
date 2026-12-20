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
SELECT CONCAT(sp.first_name, ' ', sp.last_name) AS student_name,
       grp.group_name,
       cr.course_name,
       enr.grade,
       CONCAT(lp.first_name, ' ', lp.last_name) AS lecturer_name
FROM enrolment enr
INNER JOIN student st ON st.student_id = enr.student_id
INNER JOIN person sp ON sp.person_id = st.person_id
INNER JOIN student_group_assignment ga ON ga.student_id = st.student_id
INNER JOIN student_group grp ON grp.group_id = ga.group_id
INNER JOIN course cr ON cr.course_id = enr.course_id
INNER JOIN course_teacher ct ON ct.course_id = cr.course_id
INNER JOIN professor prof ON prof.professor_id = ct.professor_id
INNER JOIN person lp ON lp.person_id = prof.person_id
WHERE enr.grade IS NOT NULL
  AND enr.grade < 60
  AND (ct.professor_role = 'lecturer' OR ct.professor_role = 'full_ownership')
ORDER BY enr.grade, grp.group_name, student_name, cr.course_name;
