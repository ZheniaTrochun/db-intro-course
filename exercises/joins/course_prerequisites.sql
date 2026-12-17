-- Завдання:
--      Сформувати список усіх курсів разом з їхніми пре-реквізитами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - назва пре-реквізиту (prerequisite_name)
--      Включити усі курси, навіть ті, що не мають пре-реквізитів
--      Результат відсортувати за:
--          - назвою курсу, потім за назвою пре-реквізиту

-- Рішення:
SELECT
    main_course.course_name,
    prerequisite.course_name AS prerequisite_name
FROM course AS main_course
LEFT JOIN course_prerequisite AS prerequisite_link USING (course_id)
LEFT JOIN course AS prerequisite
    ON prerequisite.course_id = prerequisite_link.prerequisite_course_id
ORDER BY main_course.course_name, prerequisite_name;
