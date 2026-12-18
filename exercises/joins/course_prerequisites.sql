-- Завдання:
--      Сформувати список усіх курсів разом з їхніми пре-реквізитами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - назва пре-реквізиту (prerequisite_name)
--      Включити усі курси, навіть ті, що не мають пре-реквізитів
--      Результат відсортувати за:
--          - назвою курсу, потім за назвою пре-реквізиту

-- Рішення:

select 
    course.course_name as course_name,
    prerequisite_course.course_name as prerequisite_name
from
course
    left join 
course_prerequisite
    on course.course_id = course_prerequisite.course_id
    left join 
course as prerequisite_course
    on prerequisite_course.course_id = course_prerequisite.prerequisite_course_id
order by course.course_name, prerequisite_course.course_name
