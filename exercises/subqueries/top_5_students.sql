-- Завдання:
--      Знайти топ-5 студентів у кожному курсі за отриманими балами
--      Очікувані колонки результату:
--          - назва курсу (course_name)
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (student_full_name)
--          - бал (grade)
--          - ранг (rank) - за балом, іменем студента та ідентифікатором студента
--      Результат відсортувати за:
--          - назвою курсу, потім за рангом (зростання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:

WITH ranked AS (
    SELECT
        e.course_id,
        e.student_id,
        e.grade,
        pe.first_name || ' ' || pe.last_name AS student_full_name,
        ROW_NUMBER() OVER (
            PARTITION BY e.course_id
            ORDER BY e.grade DESC, pe.first_name || ' ' || pe.last_name, e.student_id
        ) AS rank
    FROM enrolment e
    JOIN student st ON st.student_id = e.student_id
    JOIN person pe ON pe.person_id = st.person_id
    WHERE e.grade IS NOT NULL
)
SELECT
    c.course_name,
    r.student_id,
    r.student_full_name,
    r.grade,
    r.rank
FROM ranked r
JOIN course c ON c.course_id = r.course_id
WHERE r.rank <= 5
ORDER BY c.course_name, r.rank, r.student_full_name, r.student_id;
