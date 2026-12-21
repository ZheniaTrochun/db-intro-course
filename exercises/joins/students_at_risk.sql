SELECT
    student_person.first_name || ' ' || student_person.last_name AS student_name,
    sg.group_name AS group_name,
    c.course_name AS course_name,
    e.grade AS grade,
    lecturer_person.first_name || ' ' || lecturer_person.last_name AS lecturer_name
FROM enrolment e
JOIN student s
    ON s.student_id = e.student_id
JOIN person student_person
    ON student_person.person_id = s.person_id
JOIN student_group_assignment sga
    ON sga.student_id = s.student_id
JOIN student_group sg
    ON sg.group_id = sga.group_id
JOIN course c
    ON c.course_id = e.course_id
JOIN course_teacher ct
    ON ct.course_id = c.course_id
JOIN professor lecturer
    ON lecturer.professor_id = ct.professor_id
JOIN person lecturer_person
    ON lecturer_person.person_id = lecturer.person_id
WHERE e.grade IS NOT NULL
  AND e.grade < 60
  AND ct.professor_role = 'lecturer'
ORDER BY
    e.grade ASC,
    sg.group_name,
    student_name,
    c.course_name;