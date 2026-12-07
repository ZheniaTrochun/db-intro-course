-- 1. Усі студенти
SELECT * FROM students;

-- 2. Імена та email студентів групи ІМ-21
SELECT full_name, email FROM students WHERE group_name = 'ІМ-21';

-- 3. Розклад студента 1
SELECT * FROM lessons WHERE student_id = 1;

-- 4. Домашні завдання в процесі
SELECT * FROM homeworks WHERE status = 'in progress';

-- 5. Завдання з дедлайном до 15 листопада
SELECT title, due_date FROM homeworks WHERE due_date < '2026-11-15';

-- 6. Нотатки з предмета Бази даних
SELECT title, content FROM notes WHERE subject_id = 1;

-- 7. Новий студент
INSERT INTO students (id, full_name, group_name, email) VALUES
    (5, 'Денис Гриценко', 'ІМ-21', 'denys.hrytsenko@kpi.ua');
SELECT * FROM students;

-- 8. Нове домашнє завдання
INSERT INTO homeworks (id, student_id, subject_id, title, start_date, due_date, status) VALUES
    (6, 1, 3, 'Задача про графи', '2026-11-10', '2026-11-17', 'not started');
SELECT * FROM homeworks WHERE id = 6;

-- 9. Лабораторну 2 відмітили як виконану
UPDATE homeworks SET status = 'done' WHERE id = 2;
SELECT * FROM homeworks WHERE id = 2;

-- 10. Зміна email студента 1
UPDATE students SET email = 'ivan.p@kpi.ua' WHERE id = 1;
SELECT * FROM students WHERE id = 1;

-- 11. Видалили нотатку про алгоритми
DELETE FROM notes WHERE id = 4;
SELECT * FROM notes;

-- 12. Видалили середу з розкладу студента 4
DELETE FROM lessons WHERE student_id = 4 AND subject_id = 4;
SELECT * FROM lessons;
