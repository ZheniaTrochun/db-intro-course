-- Завдання:
--      Для кожного студента знайти його середній бал у порівнянні з середнім балом по групі
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - назва групи (group_name)
--          - середній бал по групі (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - за назвою групи, потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
WITH totals AS (
    SELECT s.student_id,
           p.first_name || ' ' || p.last_name AS full_name,
           SUM(e.grade) AS grade_sum,
           COUNT(e.grade) AS grade_count
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, p.first_name, p.last_name
)
SELECT t.student_id,
       t.full_name,
       ROUND(t.grade_sum * 1.0 / NULLIF(t.grade_count, 0), 2) AS avg_student_grade,
       g.group_name,
       ROUND(SUM(t.grade_sum) OVER (PARTITION BY g.group_id) * 1.0
             / NULLIF(SUM(t.grade_count) OVER (PARTITION BY g.group_id), 0), 2) AS avg_group_grade
FROM totals t
JOIN student_group_assignment sga ON sga.student_id = t.student_id
JOIN student_group g ON g.group_id = sga.group_id
ORDER BY g.group_name, t.full_name, t.student_id;
