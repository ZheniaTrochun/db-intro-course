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

WITH group_avg AS (
    SELECT sga.group_id,
    AVG(e.grade) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON e.student_id = sga.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT s.student_id,
p.first_name || ' ' || p.last_name AS full_name,
ROUND(AVG(e.grade), 2) AS avg_student_grade,
sg.group_name,
ROUND(ga.avg_grade, 2) AS avg_group_grade
FROM student s
JOIN person p ON p.person_id = s.person_id
JOIN student_group_assignment sga ON sga.student_id = s.student_id
JOIN student_group sg ON sg.group_id = sga.group_id
JOIN group_avg ga ON ga.group_id = sg.group_id
JOIN enrolment e ON e.student_id = s.student_id
WHERE e.grade IS NOT NULL
GROUP BY s.student_id, p.first_name, p.last_name, sg.group_id, sg.group_name, ga.avg_grade
ORDER BY sg.group_name, full_name, s.student_id;
