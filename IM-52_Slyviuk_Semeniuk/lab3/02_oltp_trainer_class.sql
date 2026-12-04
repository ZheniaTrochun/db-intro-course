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


-- Нове заняття і запис на нього нової клієнтки Анни (в одній транзакції)
BEGIN;
INSERT INTO GroupClass (club_id, trainer_id, name, start_time, duration_minutes, max_participants)
VALUES (2, 3, 'Ранковий пілатес', '2026-12-10 08:00', 50, 12);

INSERT INTO Booking (client_id, class_id, status)
VALUES (5, 5, 'booked');
COMMIT;

-- Перевіряємо нове заняття і запис
SELECT * FROM GroupClass WHERE class_id = 5;
SELECT * FROM Booking WHERE class_id = 5;

-- Ірина прийшла на йогу: змінюємо статус запису
SELECT booking_id, status FROM Booking WHERE client_id = 3 AND class_id = 1;

UPDATE Booking
SET status = 'attended'
WHERE client_id = 3 AND class_id = 1;

SELECT booking_id, status FROM Booking WHERE client_id = 3 AND class_id = 1;

-- Кросфіт переносять на годину пізніше
UPDATE GroupClass
SET start_time = '2026-12-08 19:00'
WHERE class_id = 2;

SELECT class_id, name, start_time FROM GroupClass WHERE class_id = 2;


-- Видаляємо скасований запис Ірини на пілатес
SELECT * FROM Booking WHERE status = 'cancelled';

DELETE FROM Booking
WHERE client_id = 3 AND class_id = 3 AND status = 'cancelled';

SELECT * FROM Booking WHERE status = 'cancelled';