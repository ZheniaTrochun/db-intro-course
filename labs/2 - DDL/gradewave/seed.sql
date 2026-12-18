BEGIN;

INSERT INTO groups (code) VALUES
    ('ГРУПА-1'),
    ('ГРУПА-2'),
    ('ГРУПА-3');

INSERT INTO students (group_id, student_number, full_name) VALUES
    (1, 'СТУДЕНТ-1', 'Студент Тестовий 1'),
    (1, 'СТУДЕНТ-2', 'Студент Тестовий 2'),
    (2, 'СТУДЕНТ-3', 'Студент Тестовий 3'),
    (3, 'СТУДЕНТ-4', 'Студент Тестовий 4');

INSERT INTO teachers (full_name, email) VALUES
    ('Вчитель Тестовий 1', 'teacher1@example.test'),
    ('Вчитель Тестовий 2', 'teacher2@example.test'),
    ('Вчитель Тестовий 3', 'teacher3@example.test');

INSERT INTO courses (code, title) VALUES
    ('DB', 'Бази даних'),
    ('NET', 'Комп’ютерні мережі'),
    ('MATH', 'Дискретна математика');

INSERT INTO course_offerings (course_id, group_id, teacher_id, academic_year, term) VALUES
    (1, 1, 1, 2026, 1),
    (2, 2, 2, 2026, 1),
    (3, 3, 3, 2026, 2),
    (1, 1, 1, 2026, 2);

INSERT INTO enrollments (offering_id, student_id) VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (3, 4),
    (4, 1);

INSERT INTO assessments (offering_id, title, max_score, status) VALUES
    (1, 'Р1', 20, 'open'),
    (1, 'Р2', 30, 'open'),
    (2, 'Р3', 10, 'open'),
    (3, 'Р4', 15, 'draft'),
    (4, 'Р5', 20, 'open');

INSERT INTO grades (
    enrollment_id,
    assessment_id,
    points,
    feedback,
    student_name,
    assessment_title
) VALUES
    (1, 1, 18, 'Тестовий коментар 1', 'Студент Тестовий 1', 'Р1'),
    (2, 1, 10, 'Тестовий коментар 2', 'Студент Тестовий 2', 'Р1'),
    (1, 2, 24, 'Тестовий коментар 3', 'Студент Тестовий 1', 'Р2'),
    (3, 3, 6, NULL, 'Студент Тестовий 3', 'Р3'),
    (5, 5, 0, NULL, 'Студент Тестовий 1', 'Р5');

COMMIT;
