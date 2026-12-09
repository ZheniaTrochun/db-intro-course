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

SELECT
    st.student_id,
    pe.first_name || ' ' || pe.last_name AS full_name,
    ROUND(AVG(e.grade), 2) AS avg_student_grade,
    sg.group_name,
    ROUND(AVG(AVG(e.grade)) OVER (PARTITION BY sg.group_id), 2) AS avg_group_grade
FROM student st
JOIN person pe ON pe.person_id = st.person_id
JOIN student_group_assignment sga ON sga.student_id = st.student_id
JOIN student_group sg ON sg.group_id = sga.group_id
JOIN enrolment e ON e.student_id = st.student_id
WHERE e.grade IS NOT NULL
GROUP BY st.student_id, pe.first_name, pe.last_name, sg.group_id, sg.group_name
ORDER BY sg.group_name, full_name, st.student_id;
