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
WITH ranked_students AS (
    SELECT course.course_name,
           student.student_id,
           person.first_name || ' ' || person.last_name AS student_full_name,
           enrolment.grade,
           ROW_NUMBER() OVER (
               PARTITION BY course.course_id
               ORDER BY enrolment.grade DESC, person.first_name || ' ' || person.last_name, student.student_id
           ) AS rank
    FROM enrolment
    INNER JOIN course ON enrolment.course_id = course.course_id
    INNER JOIN student ON enrolment.student_id = student.student_id
    INNER JOIN person ON student.person_id = person.person_id
    WHERE enrolment.grade IS NOT NULL
)
SELECT course_name,
       student_id,
       student_full_name,
       grade,
       rank
FROM ranked_students
WHERE rank <= 5
ORDER BY course_name, rank ASC, student_full_name, student_id;