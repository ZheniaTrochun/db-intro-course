-- Завдання:
--      Сформувати список усіх курсів разом з їхніми пре-реквізитами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - назва пре-реквізиту (prerequisite_name)
--      Включити усі курси, навіть ті, що не мають пре-реквізитів
--      Результат відсортувати за:
--          - назвою курсу, потім за назвою пре-реквізиту

-- Рішення:

select c.course_name, cp.course_name as prerequisite_name
from course c
left join course_prerequisite
    on c.course_id = course_prerequisite.course_id
left join course cp
    on course_prerequisite.prerequisite_course_id = cp.course_id
ORDER BY course_name, prerequisite_name