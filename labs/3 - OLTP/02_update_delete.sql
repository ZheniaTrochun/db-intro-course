-- ==========================================================
-- Лабораторна робота №3 (Частина 2): UPDATE та DELETE (OLTP)
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================

-- 3. UPDATE: оновлення даних із попереднім та контрольним SELECT

-- 3.1. Підтвердження оплати замовлення №4
SELECT o.order_id, o.status AS order_status, p.payment_id, p.status AS payment_status
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_id = 4;

UPDATE orders
SET status = 'paid'
WHERE order_id = 4;

UPDATE payments
SET status = 'completed',
    payment_date = CURRENT_TIMESTAMP
WHERE order_id = 4;

SELECT o.order_id, o.status AS order_status, p.payment_id, p.status AS payment_status, p.payment_date
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_id = 4;

-- 3.2. Акційне зниження ціни на навушники Sony WH-1000XM5 (product_id = 3)
SELECT product_id, name, price
FROM products
WHERE product_id = 3;

UPDATE products
SET price = 12499.00
WHERE product_id = 3;

SELECT product_id, name, price
FROM products
WHERE product_id = 3;

-- 4. DELETE: безпечне видалення тестового запису

-- 4.1. Перевірка запису перед видаленням
SELECT product_id, name, price, stock_quantity
FROM products
WHERE product_id = 6;

DELETE FROM products
WHERE product_id = 6;

-- Підтвердження видалення (має повернути 0 рядків)
SELECT product_id, name, price, stock_quantity
FROM products
WHERE product_id = 6;

-- 5. Підсумкова перевірка кількості рядків у всіх таблицях
SELECT 'categories'  AS table_name, COUNT(*) AS rows_count FROM categories
UNION ALL
SELECT 'products'    AS table_name, COUNT(*) AS rows_count FROM products
UNION ALL
SELECT 'customers'   AS table_name, COUNT(*) AS rows_count FROM customers
UNION ALL
SELECT 'orders'      AS table_name, COUNT(*) AS rows_count FROM orders
UNION ALL
SELECT 'order_items' AS table_name, COUNT(*) AS rows_count FROM order_items
UNION ALL
SELECT 'payments'    AS table_name, COUNT(*) AS rows_count FROM payments;