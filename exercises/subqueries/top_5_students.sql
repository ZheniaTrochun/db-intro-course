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
    SELECT e.course_id, e.student_id, e.grade, ROW_NUMBER() OVER (PARTITION BY e.course_id ORDER BY e.grade DESC, p.first_name || ' ' || p.last_name, e.student_id) AS rank
    FROM enrolment e
    JOIN student s USING (student_id)
    JOIN person p USING (person_id)
    WHERE e.grade IS NOT NULL
)
SELECT c.course_name, r.student_id, p.first_name || ' ' || p.last_name AS student_full_name, r.grade, r.rank
FROM ranked r
JOIN course c USING (course_id)
JOIN student s USING (student_id)
JOIN person p USING (person_id)
WHERE r.rank <= 5
ORDER BY c.course_name, r.rank ASC, student_full_name, r.student_id;