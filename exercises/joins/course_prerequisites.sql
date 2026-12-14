-- Завдання:
--      Сформувати список усіх курсів разом з їхніми пре-реквізитами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - назва пре-реквізиту (prerequisite_name)
--      Включити усі курси, навіть ті, що не мають пре-реквізитів
--      Результат відсортувати за:
--          - назвою курсу, потім за назвою пре-реквізиту

-- Рішення:

SELECT course.course_name, prerequisite_course.course_name AS prerequisite_name
FROM course
LEFT JOIN course_prerequisite ON course.course_id = course_prerequisite.course_id
LEFT JOIN course AS prerequisite_course ON course_prerequisite.prerequisite_course_id = prerequisite_course.course_id
ORDER BY course.course_name, prerequisite_name;