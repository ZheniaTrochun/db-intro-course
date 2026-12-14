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
    SELECT e.student_id, ROUND(AVG(e.grade), 2) AS avg_grade
    FROM enrolment e
    WHERE e.grade IS NOT NULL
    GROUP BY e.student_id
),
group_avg AS (
    SELECT sga.group_id, ROUND(AVG(e.grade), 2) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON e.student_id = sga.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
    st.student_id,
    pe.first_name || ' ' || pe.last_name AS full_name,
    sg.group_name,
    sa.avg_grade AS avg_student_grade,
    ga.avg_grade AS avg_group_grade
FROM student_avg sa
JOIN student st ON st.student_id = sa.student_id
JOIN person pe ON pe.person_id = st.person_id
JOIN student_group_assignment sga ON sga.student_id = st.student_id
JOIN student_group sg ON sg.group_id = sga.group_id
JOIN group_avg ga ON ga.group_id = sg.group_id
WHERE sa.avg_grade > ga.avg_grade
ORDER BY sg.group_name, avg_student_grade DESC, full_name, st.student_id;
