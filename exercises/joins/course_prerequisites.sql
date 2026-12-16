select c.course_name,
       pc.course_name as prerequisite_name
from course c
left join course_prerequisite cp on cp.course_id = c.course_id
left join course pc on pc.course_id = cp.prerequisite_course_id
order by c.course_name, pc.course_name;