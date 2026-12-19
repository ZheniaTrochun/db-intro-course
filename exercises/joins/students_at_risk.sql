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
SELECT student_person.first_name || ' ' || student_person.last_name AS student_name,
       student_group.group_name,
       course.course_name,
       enrolment.grade,
       lecturer.first_name || ' ' || lecturer.last_name AS lecturer_name
FROM enrolment
JOIN student USING (student_id)
JOIN person AS student_person USING (person_id)
JOIN student_group_assignment USING (student_id)
JOIN student_group USING (group_id)
JOIN course USING (course_id)
JOIN course_teacher USING (course_id)
JOIN professor USING (professor_id)
JOIN person AS lecturer ON lecturer.person_id = professor.person_id
WHERE enrolment.grade < 60
  AND course_teacher.professor_role IN ('lecturer', 'full_ownership')
ORDER BY grade, group_name, student_name, course_name;
