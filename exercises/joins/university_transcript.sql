-- Завдання:
--      Сформувати повну ведомість університету: для кожного запису студента на курсу, де оцінка вже виставлена,
--      показати інформацію про студента, його групу та спеціальність, курс та викладача-лектора
--      Очікувані колонки результату:
--          - повне ім'я студента (student_name)
--          - назва групи (group_name)
--          - код спеціальності (specialty_code)
--          - галузь знань (field_of_knowledge)
--          - назва курсу (course_name)
--          - кредити курсу (credits)
--          - оцінка (grade)
--          - повне ім'я лектора (lecturer_name)
--          - роль викладача на курсі (professor_role)
--      Включити тільки записи, де оцінка виставлена (grade IS NOT NULL)
--      Включити тільки активні групи (group_status = 'active')
--      Включити тільки активне призначення студента до групи (assignment_status = 'active')
--      Включити тільки активні курси (course_status = 'active')
--      Включити тільки лекторів (роль 'lecturer' або 'full_ownership')
--      Результат відсортувати за:
--          - кодом спеціальності, потім назвою групи, потім іменем студента, потім назвою курсу

-- Рішення:
SELECT
    sp.first_name || ' ' || sp.last_name AS student_name,
    sg.group_name,
    spec.specialty_code,
    spec.field_of_knowledge,
    c.course_name,
    c.credits,
    e.grade,
    lp.first_name || ' ' || lp.last_name AS lecturer_name,
    ct.professor_role AS professor_role
FROM enrolment e
JOIN student s
    ON s.student_id = e.student_id
JOIN person sp
    ON sp.person_id = s.person_id
JOIN student_group_assignment sga
    ON sga.student_id = s.student_id
    AND sga.assignment_status = 'active'
JOIN student_group sg
    ON sg.group_id = sga.group_id
    AND sg.group_status = 'active'
JOIN cohort ch
    ON ch.cohort_id = sg.cohort_id
JOIN specialties spec
    ON spec.specialty_code = ch.specialty_code
JOIN course c
    ON c.course_id = e.course_id
    AND c.course_status = 'active'
JOIN course_teacher ct
    ON ct.course_id = c.course_id
    AND ct.professor_role IN ('lecturer', 'full_ownership')
JOIN professor prf
    ON prf.professor_id = ct.professor_id
JOIN person lp
    ON lp.person_id = prf.person_id
WHERE e.grade IS NOT NULL
ORDER BY spec.specialty_code, sg.group_name, student_name, c.course_name;