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
    s.student_id,
    p.first_name || ' ' || p.last_name AS full_name,
    ROUND(AVG(e.grade), 2) AS avg_student_grade,
    sg.group_name,
    ROUND(AVG(AVG(e.grade)) OVER (PARTITION BY sg.group_id), 2) AS avg_group_grade
FROM student AS s
JOIN person AS p
    ON p.person_id = s.person_id
JOIN student_group_assignment AS sga
    ON sga.student_id = s.student_id
JOIN student_group AS sg
    ON sg.group_id = sga.group_id
LEFT JOIN enrolment AS e
    ON e.student_id = s.student_id
GROUP BY
    s.student_id,
    p.first_name,
    p.last_name,
    sg.group_id,
    sg.group_name
ORDER BY sg.group_name, full_name, s.student_id;