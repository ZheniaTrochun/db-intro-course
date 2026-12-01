-- Завдання:
--      Сформувати список усіх курсів разом з їхніми пре-реквізитами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - назва пре-реквізиту (prerequisite_name)
--      Включити усі курси, навіть ті, що не мають пре-реквізитів
--      Результат відсортувати за:
--          - назвою курсу, потім за назвою пре-реквізиту

-- Рішення:
SELECT c.course_name, p.course_name AS prerequisite_name
FROM course c
LEFT JOIN course_prerequisite cp USING (course_id)
LEFT JOIN course p ON p.course_id = cp.prerequisite_course_id
ORDER BY c.course_name, prerequisite_name;

-- про USING тоже вичитала з лекції, lectures/05 - JOINs and set operations
-- а другий LEFT JOIN, з тією ж таблицею course, потрібен, щоб отримати саме назву пре-реквізиту