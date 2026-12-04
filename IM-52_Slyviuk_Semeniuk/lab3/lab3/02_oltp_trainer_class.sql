-- ЛР3, частина 2 (Trainer, GroupClass, Booking).
-- Запускати після 01_oltp_club_client.sql.

-- Тренери клубу «FitNet Центр»
SELECT first_name, last_name, specialization
FROM Trainer
WHERE club_id = 1;

-- Розклад на 8 грудня з іменем тренера
SELECT g.name, g.start_time, t.first_name, t.last_name
FROM GroupClass g
JOIN Trainer t ON t.trainer_id = g.trainer_id
WHERE g.start_time::date = '2026-12-08';

-- Хто записаний на «Йогу для початківців»
SELECT c.first_name, c.last_name, b.status
FROM Booking b
JOIN Client c ON c.client_id = b.client_id
WHERE b.class_id = 1;