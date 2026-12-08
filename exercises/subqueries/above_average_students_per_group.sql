-- Завдання:
--      Знайти студентів, чий середній бал перевищує середній бал їхньої групи
--      Використати два CTE: один для середнього балу студента, інший для середнього балу групи
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - назва групи (group_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - середній бал групи (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - назвою групи, потім за середнім балом студента (спадання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
WITH student_avg AS (
    SELECT
    e.student_id,
    AVG(e.grade) AS avg_grade
    FROM enrolment e
    WHERE e.grade IS NOT NULL
    GROUP BY e.student_id
),
group_avg AS (
    SELECT
    sga.group_id,
    AVG(e.grade) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON sga.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
s.student_id,
p.first_name || ' ' || p.last_name AS full_name,
sg.group_name,
ROUND(sa.avg_grade, 2) AS avg_student_grade,
ROUND(ga.avg_grade, 2) AS avg_group_grade
FROM student s
JOIN person p ON s.person_id = p.person_id
JOIN student_group_assignment sga ON s.student_id = sga.student_id
JOIN student_group sg ON sga.group_id = sg.group_id
JOIN student_avg sa ON s.student_id = sa.student_id
JOIN group_avg ga ON sg.group_id = ga.group_id
WHERE ROUND(sa.avg_grade, 2) > ROUND(ga.avg_grade, 2)
ORDER BY sg.group_name, avg_student_grade DESC, full_name, s.student_id;
