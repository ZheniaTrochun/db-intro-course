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
    c.course_name AS course_name,
    prereq.course_name AS prerequisite_name
FROM course c
LEFT JOIN course_prerequisite cp
    ON c.course_id = cp.course_id
LEFT JOIN course prereq
    ON cp.prerequisite_course_id = prereq.course_id
ORDER BY
    c.course_name,
    prereq.course_name;
