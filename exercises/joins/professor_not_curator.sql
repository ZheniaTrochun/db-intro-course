SELECT
    p.first_name || ' ' || p.last_name AS professor_name,
    pr.job_title AS job_title
FROM professor pr
JOIN person p
    ON p.person_id = pr.person_id
WHERE pr.professor_status = 'active'
  AND NOT EXISTS (
      SELECT 1
      FROM student_group sg
      WHERE sg.curator_id = pr.professor_id
  )
ORDER BY professor_name;