-- Лабораторна робота 3
-- Автор: Ліза
-- Маніпулювання даними (OLTP)

-- 1. SELECT: знайти клієнтів
SELECT customer_id, first_name, last_name, email
FROM customers
WHERE email LIKE '%@example.com';


-- 2. SELECT: знайти неоплачені бронювання
SELECT booking_id, customer_id, status, created_at, expires_at
FROM bookings
WHERE status = 'pending';


-- 3. SELECT: переглянути платежі
SELECT payment_id, booking_id, amount, method, paid_at
FROM payments
WHERE amount > 0;


-- 4. INSERT: додати нового клієнта
INSERT INTO customers (first_name, last_name, email, phone)
VALUES ('Тест', 'Литвиненко', 'liza.lab3@example.com', '+380501112233')
ON CONFLICT (email) DO NOTHING;


-- 5. INSERT: створити бронювання клієнта
INSERT INTO bookings (customer_id, status, expires_at)
SELECT c.customer_id, 'pending', now() + INTERVAL '15 minutes'
FROM customers c
WHERE c.email = 'liza.lab3@example.com'
AND NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.customer_id = c.customer_id
);


-- 6. UPDATE: змінити телефон клієнта

-- Перевірка перед UPDATE
SELECT customer_id, email, phone
FROM customers
WHERE email = 'liza.lab3@example.com';

UPDATE customers
SET phone = '+380671234567'
WHERE email = 'liza.lab3@example.com';


-- 7. UPDATE: змінити статус бронювання

-- Перевірка перед UPDATE
SELECT booking_id, status
FROM bookings
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE email = 'liza.lab3@example.com'
)
AND status = 'pending';

UPDATE bookings
SET status = 'cancelled'
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE email = 'liza.lab3@example.com'
)
AND status = 'pending';


-- 8. DELETE: видалити квитки скасованих бронювань
-- Видалення демонстраційне, дані відновлюються через ROLLBACK

BEGIN;

SELECT t.ticket_id, t.booking_id, t.screening_id, t.seat_id
FROM tickets t
JOIN bookings b ON b.booking_id = t.booking_id
WHERE b.status = 'cancelled';

DELETE FROM tickets
WHERE ticket_id IN (
    SELECT t.ticket_id
    FROM tickets t
    JOIN bookings b ON b.booking_id = t.booking_id
    WHERE b.status = 'cancelled'
);

SELECT t.ticket_id, t.booking_id, t.screening_id, t.seat_id
FROM tickets t
JOIN bookings b ON b.booking_id = t.booking_id
WHERE b.status = 'cancelled';

ROLLBACK;


-- 9. DELETE: видалити тестове бронювання
-- Видалення демонстраційне, дані відновлюються через ROLLBACK

BEGIN;

SELECT booking_id, customer_id, status
FROM bookings
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE email = 'liza.lab3@example.com'
);

DELETE FROM bookings
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE email = 'liza.lab3@example.com'
);

SELECT booking_id, customer_id, status
FROM bookings
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE email = 'liza.lab3@example.com'
);

ROLLBACK;
