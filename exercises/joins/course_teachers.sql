-- Завдання:
--      Вивести список усіх активних курсів разом з іменами їхніх викладачів та їхніми ролями
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - повне ім'я викладача (professor_name)
--          - роль викладача на курсі (role)
--      Включити тільки курси зі статусом 'активний'
--      Результат відсортувати за:
--          - назвою курсу, потім за роллю викладача

-- Рішення:

SELECT course.course_name, person.first_name || ' ' || person.last_name AS professor_name, 
course_teacher.professor_role AS role
FROM course
INNER JOIN course_teacher ON course.course_id = course_teacher.course_id
INNER JOIN professor ON course_teacher.professor_id = professor.professor_id
INNER JOIN person ON professor.person_id = person.person_id
WHERE course.course_status = 'active'
ORDER BY course.course_name, course_teacher.professor_role;