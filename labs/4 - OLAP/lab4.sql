-- 1. Загальна кількість студентів
SELECT COUNT(*) AS total FROM students;

-- 2. Кількість домашніх завдань за кожним предметом
SELECT subject_id, COUNT(*) AS amount FROM homeworks GROUP BY subject_id;

-- 3. Найближчий і найдальший дедлайни
SELECT MIN(due_date), MAX(due_date) FROM homeworks;

-- 4. Дні, коли 2 і більше уроків
SELECT day_of_week, COUNT(*) AS amount FROM lessons GROUP BY day_of_week HAVING COUNT(*) > 1;
