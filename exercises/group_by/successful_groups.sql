-- Завдання:
--      Знайти групи, в яких середній бал студентів вищий за 75
--      Очікувані колонки результату:
--          - назва групи (group_name)
--          - кількість студентів у групі (student_count)
--          - середній бал групи (avg_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - середнім балом (спадання), потім за назвою групи

-- Рішення:

SELECT
    sg.group_name AS group_name,
    COUNT(DISTINCT CASE
        WHEN e.grade IS NOT NULL THEN sga.student_id
    END) AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM student_group sg
JOIN student_group_assignment sga
    ON sg.group_id = sga.group_id
JOIN enrolment e
    ON sga.student_id = e.student_id
GROUP BY
    sg.group_id,
    sg.group_name
HAVING AVG(e.grade) > 75
ORDER BY
    avg_grade DESC,
    group_name ASC;

