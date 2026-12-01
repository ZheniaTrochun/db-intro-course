-- ==========================================================
-- Лабораторна робота №4 (Частина 1): Агрегація, GROUP BY та HAVING (OLAP)
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================

-- 1.1. Базова агрегація по одній таблиці (загальна статистика платежів)
SELECT COUNT(*) AS total_payments,
       SUM(amount) AS total_revenue,
       ROUND(AVG(amount), 2) AS avg_payment,
       MIN(amount) AS min_payment,
       MAX(amount) AS max_payment
FROM payments
WHERE status = 'completed';

-- 1.2. Групування даних (GROUP BY): виручка та середній чек за способами оплати
SELECT payment_method,
       COUNT(*) AS transactions_count,
       SUM(amount) AS total_amount,
       ROUND(AVG(amount), 2) AS avg_amount
FROM payments
WHERE status = 'completed'
GROUP BY payment_method
ORDER BY total_amount DESC;

-- 1.3. Фільтрування груп (HAVING): способи оплати із загальною сумою понад 30 000 грн
SELECT payment_method,
       COUNT(*) AS transactions_count,
       SUM(amount) AS total_amount
FROM payments
WHERE status = 'completed'
GROUP BY payment_method
HAVING SUM(amount) > 30000.00
ORDER BY total_amount DESC;

-- 1.4. Багатотаблична агрегація: загальна кількість замовлень і витрачена сума по кожному клієнту
SELECT c.customer_id,
       c.full_name,
       COUNT(DISTINCT o.order_id) AS orders_count,
       SUM(oi.quantity) AS total_items_bought,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC;

-- 1.5. Багатотаблична агрегація з HAVING: категорії товарів із виручкою понад 20 000 грн
SELECT cat.name AS category_name,
       COUNT(DISTINCT p.product_id) AS products_sold,
       SUM(oi.quantity) AS total_units_sold,
       SUM(oi.quantity * oi.unit_price) AS category_revenue
FROM categories cat
JOIN products p ON cat.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY cat.category_id, cat.name
HAVING SUM(oi.quantity * oi.unit_price) > 20000.00
ORDER BY category_revenue DESC;