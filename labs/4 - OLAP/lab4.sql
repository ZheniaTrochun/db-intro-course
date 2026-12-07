-- 1. Загальна кількість студентів
SELECT COUNT(*) AS total FROM students;

-- 2. Кількість домашніх завдань за кожним предметом
SELECT subject_id, COUNT(*) AS amount FROM homeworks GROUP BY subject_id;

-- 3. Найближчий і найдальший дедлайни
SELECT MIN(due_date), MAX(due_date) FROM homeworks;

-- 4. Дні, коли 2 і більше уроків
SELECT day_of_week, COUNT(*) AS amount FROM lessons GROUP BY day_of_week HAVING COUNT(*) > 1;

-- 5. Розклад з іменами студентів і назвами предметів (INNER JOIN)
SELECT st.full_name, s.name, l.day_of_week, l.start_time
FROM lessons l
INNER JOIN students st ON l.student_id = st.id
INNER JOIN subjects s ON l.subject_id = s.id;

-- 6. Всі студенти та їхні домашні завдання (LEFT JOIN)
SELECT st.full_name, h.title FROM students st
LEFT JOIN homeworks h ON st.id = h.student_id;

-- 7. Всі викладачі та їхні предмети (RIGHT JOIN)
SELECT t.full_name, s.name FROM subjects s
RIGHT JOIN teachers t ON s.teacher_id = t.id;

-- 8. Студенти, у яких є нотатки з Вищої математики (підзапит)
SELECT full_name FROM students
WHERE id IN (SELECT student_id FROM notes WHERE subject_id = 2);

-- 9. Завдання з дедлайном пізніше за найближчий (підзапит)
SELECT title, due_date FROM homeworks
WHERE due_date > (SELECT MIN(due_date) FROM homeworks);

-- 10. Студенти без виконаних завдань (підзапит)
SELECT full_name FROM students
WHERE id NOT IN (SELECT student_id FROM homeworks WHERE status='done');
