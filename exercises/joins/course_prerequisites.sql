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
c.name as course_name,
ccp.name as prerequisite_name
from course_prerequisite as cp
right join course as c on c.course_id = cp.course_id
left join course as ccp on ccp.course_id = cp.prerequisite_course_id
order by course_name, prerequisite_name