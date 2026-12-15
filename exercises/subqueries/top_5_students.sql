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
    SELECT c.course_name AS course_name,
        s.student_id AS student_id,
        p.first_name || ' ' || p.last_name AS student_full_name,
        e.grade AS grade,
        ROW_NUMBER() OVER (
            PARTITION BY c.course_id
            ORDER BY e.grade DESC, p.first_name || ' ' || p.last_name, s.student_id
        ) AS rank
    FROM enrolment e
    JOIN student s ON s.student_id = e.student_id
    JOIN person p ON p.person_id = s.person_id
    JOIN course c ON c.course_id = e.course_id
    WHERE e.grade IS NOT NULL
)
SELECT r.course_name AS course_name,
    r.student_id AS student_id,
    r.student_full_name AS student_full_name,
    r.grade AS grade,
    r.rank AS rank
FROM ranked r
WHERE r.rank <= 5
ORDER BY r.course_name, r.rank, r.student_full_name, r.student_id;