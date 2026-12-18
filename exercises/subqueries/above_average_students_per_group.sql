WITH student_avg AS (
    SELECT student_id,
           ROUND(AVG(grade), 2) AS avg_student_grade
    FROM enrolment
    GROUP BY student_id
),
     group_avg AS (
         SELECT sga.group_id,
                ROUND(AVG(e.grade), 2) AS avg_group_grade
         FROM student_group_assignment sga
                  INNER JOIN enrolment e USING (student_id)
         GROUP BY sga.group_id
     )
SELECT s.student_id,
       p.first_name || ' ' || p.last_name AS full_name,
       sg.group_name,
       sa.avg_student_grade,
       ga.avg_group_grade
FROM student s
         INNER JOIN person p USING (person_id)
         INNER JOIN student_avg sa USING (student_id)
         INNER JOIN student_group_assignment sga USING (student_id)
         INNER JOIN student_group sg USING (group_id)
         INNER JOIN group_avg ga USING (group_id)
WHERE sa.avg_student_grade > ga.avg_group_grade
ORDER BY sg.group_name, sa.avg_student_grade DESC, full_name, s.student_id;
