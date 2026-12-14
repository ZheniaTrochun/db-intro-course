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


SELECT student.student_id, person.first_name || ' ' || person.last_name AS full_name,
ROUND(AVG(enrolment.grade), 2) AS avg_student_grade, student_group.group_name,
ROUND(AVG(AVG(enrolment.grade)) OVER (PARTITION BY student_group.group_id), 2) AS avg_group_grade
FROM student
INNER JOIN person ON student.person_id = person.person_id
INNER JOIN student_group_assignment ON student.student_id = student_group_assignment.student_id
INNER JOIN student_group ON student_group_assignment.group_id = student_group.group_id
LEFT JOIN enrolment ON student.student_id = enrolment.student_id
GROUP BY student.student_id, person.first_name, person.last_name, student_group.group_id, student_group.group_name
ORDER BY student_group.group_name, full_name, student.student_id;