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
WITH graded_students AS (
    SELECT enrolment.course_id,
           enrolment.student_id,
           person.first_name || ' ' || person.last_name AS student_full_name,
           enrolment.grade
    FROM enrolment
    JOIN student USING (student_id)
    JOIN person USING (person_id)
    WHERE enrolment.grade IS NOT NULL
),
ranked_students AS (
    SELECT graded_students.*,
           RANK() OVER (
               PARTITION BY course_id
               ORDER BY grade DESC, student_full_name, student_id
           ) AS rank
    FROM graded_students
)
SELECT course.course_name, student_id, student_full_name, grade, rank
FROM ranked_students
JOIN course USING (course_id)
WHERE rank <= 5
ORDER BY course_name, rank, student_full_name, student_id;
