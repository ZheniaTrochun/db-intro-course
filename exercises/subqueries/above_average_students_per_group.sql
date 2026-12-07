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
        sga.student_id,
        sga.group_id,
        ROUND(AVG(e.grade), 2) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON sga.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.student_id, sga.group_id
),
group_avg AS (
    SELECT
        sga.group_id,
        ROUND(AVG(e.grade), 2) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON sga.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
    s.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    g.group_name,
    sa.avg_grade AS avg_student_grade,
    ga.avg_grade AS avg_group_grade
FROM student_avg sa
JOIN group_avg ga ON sa.group_id = ga.group_id
JOIN student s ON sa.student_id = s.student_id
JOIN person p ON s.person_id = p.person_id
JOIN student_group g ON sa.group_id = g.group_id
WHERE sa.avg_grade > ga.avg_grade
ORDER BY g.group_name, avg_student_grade DESC, full_name, s.student_id;
