
-- Лабораторна робота 4
-- Автор: Ліза
-- Аналітичні запити (OLAP)

-- ==========================================
-- 1. Виторг кінотеатру за місяцями
-- SUM + GROUP BY
-- ==========================================

SELECT
    DATE_TRUNC('month', paid_at) AS month,
    SUM(amount) AS total_revenue
FROM payments
GROUP BY DATE_TRUNC('month', paid_at)
ORDER BY month;


-- ==========================================
-- 2. Клієнти, які придбали більше двох квитків
-- COUNT + GROUP BY + HAVING
-- ==========================================

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(t.ticket_id) AS tickets_purchased
FROM customers c
JOIN bookings b ON b.customer_id = c.customer_id
JOIN tickets t ON t.booking_id = b.booking_id
WHERE b.status = 'paid'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(t.ticket_id) > 1
ORDER BY tickets_purchased DESC;


-- ==========================================
-- 3. Середня, мінімальна та максимальна
-- ціна квитка за способами оплати
-- AVG + MIN + MAX + GROUP BY
-- ==========================================

SELECT
    p.method AS payment_method,
    AVG(t.price) AS average_ticket_price,
    MIN(t.price) AS minimum_ticket_price,
    MAX(t.price) AS maximum_ticket_price
FROM payments p
JOIN bookings b ON b.booking_id = p.booking_id
JOIN tickets t ON t.booking_id = b.booking_id
GROUP BY p.method
ORDER BY p.method;


-- ==========================================
-- 4. Кількість бронювань за статусами
-- COUNT + GROUP BY
-- ==========================================

SELECT
    status,
    COUNT(booking_id) AS bookings_count
FROM bookings
GROUP BY status
ORDER BY status;
