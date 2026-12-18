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

WITH student_avg AS (
    SELECT
        s.student_id,
        p.first_name || ' ' || p.last_name AS full_name,
        sg.group_id,
        sg.group_name,
        AVG(e.grade)                       AS avg_student_grade_raw
    FROM student s
        INNER JOIN person p ON p.person_id = s.person_id
        LEFT JOIN student_group_assignment sga ON sga.student_id = s.student_id
        LEFT JOIN student_group sg ON sg.group_id = sga.group_id
        LEFT JOIN enrolment e ON e.student_id = s.student_id
    GROUP BY
        s.student_id,
        p.first_name,
        p.last_name,
        sg.group_id,
        sg.group_name
)
SELECT
    student_id,
    full_name,
    ROUND(avg_student_grade_raw, 2)                                      AS avg_student_grade,
    group_name,
    ROUND(AVG(avg_student_grade_raw) OVER (PARTITION BY group_id), 2)    AS avg_group_grade
FROM student_avg
ORDER BY
    group_name ASC,
    full_name ASC,
    student_id ASC;
