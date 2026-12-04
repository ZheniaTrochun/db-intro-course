-- ЛР3, частина 1 (Club, Client, Membership, Payment).
-- Перед запуском виконати скрипти ЛР2.

-- Імена та email усіх клієнтів
SELECT first_name, last_name, email
FROM Client;

-- Абонементи, які діють на 15 грудня
SELECT membership_id, client_id, type, end_date
FROM Membership
WHERE start_date <= '2026-12-15' AND end_date >= '2026-12-15';

-- Клієнти клубу «FitNet Центр»
SELECT c.first_name, c.last_name, m.type
FROM Client c
JOIN Membership m ON m.client_id = c.client_id
WHERE m.club_id = 1;

-- Оплати карткою понад 1000 грн
SELECT payment_id, membership_id, amount, payment_date
FROM Payment
WHERE method = 'card' AND amount > 1000;