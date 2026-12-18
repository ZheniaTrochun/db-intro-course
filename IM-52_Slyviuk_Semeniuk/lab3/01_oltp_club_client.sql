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

-- Новий клієнт купує місячний абонемент і одразу платить (в одній транзакції)
BEGIN;
INSERT INTO Client (first_name, last_name, phone, email, birth_date)
VALUES ('Анна', 'Савчук', '+380955556677', 'anna.s@gmail.com', '2003-06-18');

INSERT INTO Membership (client_id, club_id, type, price, start_date, end_date)
VALUES (5, 2, 'monthly', 800.00, '2026-12-04', '2027-01-04');

INSERT INTO Payment (membership_id, amount, payment_date, method)
VALUES (5, 800.00, '2026-12-04', 'card');
COMMIT;

-- Перевіряємо, що клієнт і абонемент з'явились
SELECT * FROM Client WHERE client_id = 5;
SELECT * FROM Membership WHERE client_id = 5;

-- Клієнт змінив номер телефону: дивимось рядок до і після зміни
SELECT client_id, phone FROM Client WHERE client_id = 2;

UPDATE Client
SET phone = '+380639998877'
WHERE client_id = 2;

SELECT client_id, phone FROM Client WHERE client_id = 2;

-- Продовжуємо абонемент клієнтки Олени ще на місяць
UPDATE Membership
SET end_date = '2027-01-01'
WHERE membership_id = 1;

SELECT membership_id, end_date FROM Membership WHERE membership_id = 1;

-- Касир помилково вніс оплату двічі: бачимо дубль і видаляємо зайвий рядок
INSERT INTO Payment (membership_id, amount, payment_date, method)
VALUES (4, 850.00, '2026-12-04', 'cash');

SELECT * FROM Payment WHERE membership_id = 4;

DELETE FROM Payment
WHERE membership_id = 4 AND payment_date = '2026-12-04';

SELECT * FROM Payment WHERE membership_id = 4;