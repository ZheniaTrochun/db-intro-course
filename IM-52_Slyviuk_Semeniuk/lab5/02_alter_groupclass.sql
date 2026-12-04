-- ЛР5, частина 2: нормалізація GroupClass (3НФ).
-- Запускати після 01_alter_club_membership.sql.

-- Перевірка: клуб заняття завжди збігається з клубом тренера (має бути 0 рядків)
SELECT g.class_id, g.club_id AS class_club, t.club_id AS trainer_club
FROM GroupClass g
JOIN Trainer t ON t.trainer_id = g.trainer_id
WHERE g.club_id <> t.club_id;

-- 3НФ: class_id -> trainer_id -> club_id (транзитивна залежність)
-- club_id можна дізнатися через тренера, тому прибираємо його з GroupClass
ALTER TABLE GroupClass DROP COLUMN club_id;

-- Клуб заняття тепер беремо через тренера
SELECT g.name, g.start_time, cl.name AS club
FROM GroupClass g
JOIN Trainer t ON t.trainer_id = g.trainer_id
JOIN Club cl   ON cl.club_id = t.club_id;

-- Запит з ЛР4 «виручка кожного клубу» для нової схеми
SELECT c.name AS club, SUM(p.amount) AS revenue
FROM Club c
JOIN Tariff t     ON t.club_id = c.club_id
JOIN Membership m ON m.tariff_id = t.tariff_id
JOIN Payment p    ON p.membership_id = m.membership_id
GROUP BY c.name
ORDER BY revenue DESC;