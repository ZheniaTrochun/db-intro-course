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
    SELECT s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sga.group_id,
        AVG(e.grade) AS avg_grade
    FROM student s
    JOIN person p ON p.person_id = s.person_id
    JOIN student_group_assignment sga ON sga.student_id = s.student_id
    JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY s.student_id, p.first_name, p.last_name, sga.group_id
),
group_grades AS (
    SELECT sga.group_id, AVG(e.grade) AS avg_grade
    FROM student_group_assignment sga
    JOIN enrolment e ON e.student_id = sga.student_id
    GROUP BY sga.group_id
)
SELECT student_grades.student_id,
    student_grades.full_name,
    sg.group_name,
    ROUND(student_grades.avg_grade, 2) AS avg_student_grade,
    ROUND(group_grades.avg_grade, 2) AS avg_group_grade
FROM student_grades
JOIN group_grades ON group_grades.group_id = student_grades.group_id
JOIN student_group sg ON sg.group_id = student_grades.group_id
WHERE ROUND(student_grades.avg_grade, 2) > ROUND(group_grades.avg_grade, 2)
ORDER BY sg.group_name, avg_student_grade DESC, student_grades.full_name, student_grades.student_id;
