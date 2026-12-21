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
WITH student_grades AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sga.group_id,
        AVG(e.grade) AS avg_student_grade
    FROM student s
    JOIN person p ON s.person_id = p.person_id
    JOIN student_group_assignment sga ON s.student_id = sga.student_id
    JOIN enrolment e ON s.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY s.student_id, p.first_name, p.last_name, sga.group_id
),
group_grades AS (
    SELECT
        sga.group_id,
        AVG(e.grade) AS avg_group_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON sga.student_id = e.student_id
    WHERE e.grade IS NOT NULL
    GROUP BY sga.group_id
)
SELECT
    st.student_id,
    st.full_name,
    sg.group_name,
    ROUND(st.avg_student_grade, 2) AS avg_student_grade,
    ROUND(gr.avg_group_grade, 2) AS avg_group_grade
FROM student_grades st
JOIN group_grades gr ON st.group_id = gr.group_id
JOIN student_group sg ON st.group_id = sg.group_id
WHERE st.avg_student_grade > gr.avg_group_grade
ORDER BY sg.group_name ASC, st.avg_student_grade DESC, st.full_name ASC, st.student_id ASC;