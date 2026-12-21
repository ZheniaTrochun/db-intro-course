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
WITH student_ranks AS (
    SELECT cr.course_name,
           st.student_id,
           CONCAT(per.first_name, ' ', per.last_name) AS student_full_name,
           enr.grade,
           ROW_NUMBER() OVER (
               PARTITION BY cr.course_id
               ORDER BY enr.grade DESC, CONCAT(per.first_name, ' ', per.last_name), st.student_id
           ) AS rank
    FROM enrolment enr
    INNER JOIN course cr ON cr.course_id = enr.course_id
    INNER JOIN student st ON st.student_id = enr.student_id
    INNER JOIN person per ON per.person_id = st.person_id
    WHERE enr.grade IS NOT NULL
)
SELECT course_name,
       student_id,
       student_full_name,
       grade,
       rank
FROM student_ranks
WHERE rank <= 5
ORDER BY course_name, rank, student_full_name, student_id;
