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
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sga.group_id,
        round(avg(e.grade)::numeric, 2) AS avg_student_grade
    FROM student s
    INNER JOIN person p USING (person_id)
    INNER JOIN student_group_assignment sga USING (student_id)
    INNER JOIN enrolment e USING (student_id)
    WHERE e.grade IS NOT NULL
    GROUP BY s.student_id, p.first_name, p.last_name, sga.group_id
),
group_avg AS (
    SELECT
        sga.group_id,
        round(avg(e.grade)::numeric, 2) AS avg_group_grade
    FROM student_group_assignment sga
    INNER JOIN enrolment e USING (student_id)
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
    sa.student_id,
    sa.full_name,
    sg.group_name,
    sa.avg_student_grade,
    ga.avg_group_grade
FROM student_avg sa
INNER JOIN group_avg ga USING (group_id)
INNER JOIN student_group sg USING (group_id)
WHERE sa.avg_student_grade > ga.avg_group_grade
ORDER BY sg.group_name, sa.avg_student_grade DESC, sa.full_name, sa.student_id;