-- Завдання:
--      Знайти студентів, чий середній бал перевищує середній бал їхньої групи
--      Використати два CTE: один для середнього балу студента, інший для середнього балу групи
--      Очікувані колонки результату:
--          - ідентифікатор студента (student_id)
--          - повне ім'я студента (full_name)
--          - назва групи (group_name)
--          - середній бал студента (avg_student_grade) - округлити результат до 2 знаків після коми
--          - середній бал групи (avg_group_grade) - округлити результат до 2 знаків після коми
--      Результат відсортувати за:
--          - назвою групи, потім за середнім балом студента (спадання), потім за іменем студента, потім за ідентифікатором студента

-- Рішення:
WITH student_avg AS (
    SELECT student.student_id,
           person.first_name || ' ' || person.last_name AS full_name,
           student_group_assignment.group_id,
           ROUND(AVG(enrolment.grade), 2) AS avg_student_grade
    FROM student
    INNER JOIN person ON student.person_id = person.person_id
    INNER JOIN student_group_assignment ON student.student_id = student_group_assignment.student_id
    INNER JOIN enrolment ON student.student_id = enrolment.student_id
    WHERE enrolment.grade IS NOT NULL
    GROUP BY student.student_id, person.first_name, person.last_name, student_group_assignment.group_id
),
group_avg AS (
    SELECT student_group.group_id,
           student_group.group_name,
           ROUND(AVG(enrolment.grade), 2) AS avg_group_grade
    FROM student_group
    INNER JOIN student_group_assignment ON student_group.group_id = student_group_assignment.group_id
    INNER JOIN enrolment ON student_group_assignment.student_id = enrolment.student_id
    WHERE enrolment.grade IS NOT NULL
    GROUP BY student_group.group_id, student_group.group_name
)
SELECT student_avg.student_id,
       student_avg.full_name,
       group_avg.group_name,
       student_avg.avg_student_grade,
       group_avg.avg_group_grade
FROM student_avg
INNER JOIN group_avg ON student_avg.group_id = group_avg.group_id
WHERE student_avg.avg_student_grade > group_avg.avg_group_grade
ORDER BY group_avg.group_name, student_avg.avg_student_grade DESC, student_avg.full_name, student_avg.student_id;