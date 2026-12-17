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
WITH student_avg as (
    SELECT
        student_id,
        AVG(grade) as avg_student_grade
    FROM enrolment 
    WHERE grade IS NOT NULL
    GROUP BY student_id
),
group_avg as (
    SELECT 
        sga.group_id,
        AVG(e.grade) as avg_group_grade
    FROM student_group_assignment sga
    JOIN enrolment e
        ON sga.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT 
    sa.student_id,
    p.first_name || ' ' || p.last_name as full_name,
    sg.group_name,
    ROUND(sa.avg_student_grade, 2) as avg_student_grade,
    ROUND(ga.avg_group_grade, 2) as avg_group_grade
FROM person p
JOIN student s
    ON p.person_id = s.person_id
JOIN student_avg sa
    ON s.student_id = sa.student_id
JOIN student_group_assignment sga
    ON sa.student_id = sga.student_id
JOIN student_group sg
    ON sga.group_id = sg.group_id
JOIN group_avg ga
    ON sg.group_id = ga.group_id
WHERE ROUND(sa.avg_student_grade, 2) > ROUND(ga.avg_group_grade, 2)
ORDER BY sg.group_name, avg_student_grade DESC, full_name, sa.student_id;