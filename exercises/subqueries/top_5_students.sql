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
WITH ranked_students as(
    SELECT
        c.course_name,
        s.student_id,
        p.first_name || ' ' || p.last_name as student_full_name,
        e.grade,
        ROW_NUMBER() OVER (PARTITION BY e.course_id
                        ORDER BY e.grade DESC, p.first_name || ' ' || p.last_name, s.student_id) as rank
    FROM person p
    JOIN student s
        ON p.person_id = s.person_id
    JOIN enrolment e
        ON s.student_id = e.student_id
    JOIN course c
        ON e.course_id = c.course_id
    WHERE e.grade IS NOT NULL
)
SELECT *
FROM ranked_students
WHERE rank <= 5
ORDER BY course_name, rank, student_full_name, student_id;