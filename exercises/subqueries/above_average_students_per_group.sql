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
WITH st_scores AS (
    SELECT st.student_id,
           CONCAT(per.first_name, ' ', per.last_name) AS full_name,
           ga.group_id,
           ROUND(AVG(enr.grade), 2) AS avg_student_grade
    FROM student st
    INNER JOIN person per ON per.person_id = st.person_id
    INNER JOIN student_group_assignment ga ON ga.student_id = st.student_id
    INNER JOIN enrolment enr ON enr.student_id = st.student_id
    WHERE enr.grade IS NOT NULL
    GROUP BY st.student_id, per.first_name, per.last_name, ga.group_id
),
grp_scores AS (
    SELECT grp.group_id,
           grp.group_name,
           ROUND(AVG(enr.grade), 2) AS avg_group_grade
    FROM student_group grp
    INNER JOIN student_group_assignment ga ON ga.group_id = grp.group_id
    INNER JOIN student st ON st.student_id = ga.student_id
    INNER JOIN enrolment enr ON enr.student_id = st.student_id
    WHERE enr.grade IS NOT NULL
    GROUP BY grp.group_id, grp.group_name
)
SELECT ss.student_id,
       ss.full_name,
       gs.group_name,
       ss.avg_student_grade,
       gs.avg_group_grade
FROM st_scores ss
INNER JOIN grp_scores gs ON gs.group_id = ss.group_id
WHERE ss.avg_student_grade > gs.avg_group_grade
ORDER BY gs.group_name, ss.avg_student_grade DESC, ss.full_name, ss.student_id;
