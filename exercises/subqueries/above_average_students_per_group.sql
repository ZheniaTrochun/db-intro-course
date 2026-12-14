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
    SELECT s.student_id AS student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        a.group_id AS group_id,
        ROUND(AVG(e.grade), 2) AS avg_student_grade
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    JOIN enrolment e ON e.student_id = s.student_id
    JOIN student_group_assignment a ON a.student_id = s.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY s.student_id, p.first_name, p.last_name, a.group_id
),
group_avg AS (
    SELECT a.group_id AS group_id,
        ROUND(AVG(e.grade), 2) AS avg_group_grade
    FROM student_group_assignment a
    JOIN enrolment e ON e.student_id = a.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY a.group_id
)
SELECT sa.student_id AS student_id,
    sa.full_name AS full_name,
    g.group_name AS group_name,
    sa.avg_student_grade AS avg_student_grade,
    ga.avg_group_grade AS avg_group_grade
FROM student_avg sa
JOIN group_avg ga ON ga.group_id = sa.group_id
JOIN student_group g ON g.group_id = sa.group_id
WHERE sa.avg_student_grade > ga.avg_group_grade
ORDER BY g.group_name, sa.avg_student_grade DESC, sa.full_name, sa.student_id;