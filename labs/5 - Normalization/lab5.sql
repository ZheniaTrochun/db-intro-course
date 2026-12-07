DROP TABLE IF EXISTS notes;
DROP TABLE IF EXISTS homeworks;
DROP TABLE IF EXISTS lessons;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS teachers;
DROP TABLE IF EXISTS students;

CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    group_name VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE teachers (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(100) NOT NULL
);

CREATE TABLE subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    teacher_id INTEGER REFERENCES teachers(id)
);

CREATE TABLE lessons (
    id SERIAL PRIMARY KEY,
    student_id INTEGER REFERENCES students(id),
    subject_id INTEGER REFERENCES subjects(id),
    day_of_week VARCHAR(10) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CHECK (start_time < end_time)
);

CREATE TABLE homeworks (
    id SERIAL PRIMARY KEY,
    student_id INTEGER REFERENCES students(id),
    subject_id INTEGER REFERENCES subjects(id),
    title VARCHAR(200) NOT NULL,
    start_date DATE NOT NULL,
    due_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL
);

CREATE TABLE notes (
    id SERIAL PRIMARY KEY,
    student_id INTEGER REFERENCES students(id),
    subject_id INTEGER REFERENCES subjects(id),
    title VARCHAR(200) NOT NULL,
    content TEXT
);

INSERT INTO students (id, full_name, group_name, email) VALUES
    (1, 'Іван Петренко', 'ІМ-21', 'ivan.petrenko@kpi.ua'),
    (2, 'Марія Ковальчук', 'ІМ-21', 'maria.kovalchuk@kpi.ua'),
    (3, 'Олександр Шевченко', 'ІМ-22', 'oleksandr.shevchenko@kpi.ua'),
    (4, 'Анна Мельник', 'ІМ-22', 'anna.melnyk@kpi.ua');

INSERT INTO teachers (id, full_name, department) VALUES
    (1, 'Дмитро Кравець', 'Кафедра інформатики'),
    (2, 'Олена Бондаренко', 'Кафедра математики'),
    (3, 'Сергій Ткаченко', 'Кафедра кібернетики');

INSERT INTO subjects (id, name, teacher_id) VALUES
    (1, 'Бази даних', 1),
    (2, 'Вища математика', 2),
    (3, 'Алгоритми і структури даних', 3),
    (4, 'Операційні системи', 1);

INSERT INTO lessons (id, student_id, subject_id, day_of_week, start_time, end_time) VALUES
    (1, 1, 1, 'Понеділок', '09:00', '10:35'),
    (2, 1, 2, 'Понеділок', '11:00', '12:35'),
    (3, 2, 3, 'Вівторок', '13:00', '14:35'),
    (4, 3, 1, 'Вівторок', '09:00', '10:35'),
    (5, 4, 4, 'Середа', '11:00', '12:35');

INSERT INTO homeworks (id, student_id, subject_id, title, start_date, due_date, status) VALUES
    (1, 1, 1, 'Лабораторна 1 - ER діаграма', '2026-11-02', '2026-11-09', 'done'),
    (2, 1, 1, 'Лабораторна 2 - DDL', '2026-11-09', '2026-11-16', 'in progress'),
    (3, 2, 2, 'Контрольна з математики', '2026-11-05', '2026-11-12', 'in progress'),
    (4, 3, 3, 'Задачі з алгоритмів', '2026-11-03', '2026-11-10', 'done'),
    (5, 4, 4, 'Тест з операційних систем', '2026-11-07', '2026-11-14', 'not started');

INSERT INTO notes (id, student_id, subject_id, title, content) VALUES
    (1, 1, 1, 'ER діаграми', 'Кардинальність: 1:N, M:N. Для M:N потрібна таблиця сполучення.'),
    (2, 1, 2, 'Похідні', 'Таблиця похідних. Правило ланцюга для складних функцій.'),
    (3, 2, 2, 'Інтеграли', 'Таблиця основних інтегралів. Метод підстановки.'),
    (4, 3, 3, 'Складність алгоритмів', 'O(n), O(log n), O(n^2).'),
    (5, 4, 4, 'Стани процесу', 'Процес буває: новий, готовий, активний, очікує.');
