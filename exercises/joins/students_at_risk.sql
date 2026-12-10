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
select sp.first_name || ' ' || sp.last_name as student_name, group_name, course_name, grade, pp.first_name || ' ' || pp.last_name as lecturer_name from student s
join enrolment using(student_id)
join person sp on (s.person_id = sp.person_id)
join student_group_assignment using (student_id)
join student_group using(group_id)
join course using(course_id)
join course_teacher ct using (course_id)
join professor p using (professor_id)
join person pp on(p.person_id = pp.person_id)
where grade<60 and grade is not null and ct.professor_role in ('lecturer', 'full_ownership')
order by grade, group_name, student_name, course_name