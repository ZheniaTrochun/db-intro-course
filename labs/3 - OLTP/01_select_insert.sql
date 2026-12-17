-- ==========================================================
-- Лабораторна робота №3 (Частина 1): SELECT та INSERT (OLTP)
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================

-- 1. SELECT: вибірка даних із фільтрацією та об'єднанням таблиць

-- 1.1. Товари зі складу дорожчі за 10 000 грн (вибір конкретних стовпців)
SELECT product_id, name, price, stock_quantity
FROM products
WHERE price > 10000.00
ORDER BY price DESC;

-- 1.2. Замовлення з доставкою у м. Київ
SELECT order_id, customer_id, order_date, status, shipping_address
FROM orders
WHERE shipping_address LIKE '%м. Київ%';

-- 1.3. Оплачені замовлення на суму понад 25 000 грн (JOIN 3 таблиць)
SELECT o.order_id,
       c.full_name AS customer_name,
       o.status AS order_status,
       p.amount,
       p.payment_method
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE p.amount > 25000.00 AND p.status = 'completed';

-- 2. INSERT: додавання нових записів та атомарна OLTP-транзакція

-- 2.1. Додавання нового тестового товару в каталог
INSERT INTO products (category_id, name, price, stock_quantity)
VALUES (4, 'Чохол Spigen Ultra Hybrid Pixel 9 Pro XL', 1299.00, 25);

SELECT product_id, category_id, name, price, stock_quantity
FROM products
WHERE name LIKE '%Spigen%';

-- 2.2. Додавання нового покупця
INSERT INTO customers (full_name, email, phone)
VALUES ('Фалінський Констянтин Павлович', 'f.konstantin@example.com', '+380671234567');

SELECT customer_id, full_name, email, phone, created_at
FROM customers
WHERE email = 'f.konstantin@example.com';

-- 2.3. Оформлення нового замовлення в межах однієї транзакції
BEGIN;

INSERT INTO orders (customer_id, status, shipping_address)
VALUES (5, 'paid', 'м. Київ, просп. Лісовий, 12, кв. 45');

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (5, 4, 1, 9999.00);

UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id = 4;

INSERT INTO payments (order_id, amount, payment_method, status)
VALUES (5, 9999.00, 'apple_pay', 'completed');

COMMIT;

-- Перевірка створеного замовлення та оновленого залишку товару
SELECT o.order_id, c.full_name, o.status, p.amount, p.payment_method
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_id = 5;

SELECT product_id, name, stock_quantity
FROM products
WHERE product_id = 4;