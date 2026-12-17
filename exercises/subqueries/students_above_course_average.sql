-- Завдання:
--      Знайти всі оцінки студентів, які вищі за середню оцінку по відповідному курсу
--      Використати корельований підзапит у WHERE та скалярний підзапит у SELECT
--      Очікувані колонки результату:
--          - повне ім'я студента (student_name)
--          - назва курсу (course_name)
--          - оцінка студента (grade)
--          - середня оцінка по курсу (avg_course_grade) - округлити результат до 2 знаків після коми
--          - різниця між оцінкою студента та середньою по курсу (grade_difference) - округлити результат до 2 знаків після коми
--      Включити тільки записи, де оцінка виставлена (grade IS NOT NULL)
--      Результат відсортувати за:
--          - назвою курсу, потім оцінкою студента (спадання), потім іменем студента, потім назвою курсу

-- Рішення:
SELECT
    p.first_name || ' ' || p.last_name AS student_name,
    c.course_name,
    e.grade,
    ROUND(
        (SELECT AVG(e2.grade)
         FROM enrolment e2
         WHERE e2.course_id = e.course_id),
        2
    ) AS avg_course_grade,
    ROUND(
        e.grade - (SELECT AVG(e2.grade)
                   FROM enrolment e2
                   WHERE e2.course_id = e.course_id),
        2
    ) AS grade_difference
FROM enrolment e
JOIN student s
    ON s.student_id = e.student_id
JOIN person p
    ON p.person_id = s.person_id
JOIN course c
    ON c.course_id = e.course_id
WHERE e.grade IS NOT NULL
  AND e.grade > (
      SELECT AVG(e2.grade)
      FROM enrolment e2
      WHERE e2.course_id = e.course_id
  )
ORDER BY c.course_name, e.grade DESC, student_name ASC;