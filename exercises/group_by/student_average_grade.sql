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
WITH avg_per_student AS (
    SELECT st.student_id,
           CONCAT(per.first_name, ' ', per.last_name) AS full_name,
           grp.group_id,
           grp.group_name,
           AVG(enr.grade) AS avg_student_grade
    FROM student st
    INNER JOIN person per ON per.person_id = st.person_id
    INNER JOIN student_group_assignment ga ON ga.student_id = st.student_id
    INNER JOIN student_group grp ON grp.group_id = ga.group_id
    LEFT JOIN enrolment enr ON enr.student_id = st.student_id
    GROUP BY st.student_id, per.first_name, per.last_name, grp.group_id, grp.group_name
)
SELECT student_id,
       full_name,
       ROUND(avg_student_grade, 2) AS avg_student_grade,
       group_name,
       ROUND(AVG(avg_student_grade) OVER (PARTITION BY group_id), 2) AS avg_group_grade
FROM avg_per_student
ORDER BY group_name, full_name, student_id;
