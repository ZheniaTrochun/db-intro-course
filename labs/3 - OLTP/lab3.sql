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
