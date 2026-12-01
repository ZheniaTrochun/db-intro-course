-- ==========================================================
-- Лабораторна робота №4 (Частина 2): JOIN та підзапити (OLAP)
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================

-- 2. Запити з різними типами JOIN

-- 2.1. INNER JOIN: деталізація всіх позицій у замовленнях із даними клієнта та товару
SELECT o.order_id,
       o.order_date,
       c.full_name AS customer_name,
       p.name AS product_name,
       oi.quantity,
       oi.unit_price,
       (oi.quantity * oi.unit_price) AS line_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_id, oi.order_item_id;

-- 2.2. LEFT JOIN: усі товари з каталогу та кількість їх замовлень (включно з тими, що не замовлялися)
SELECT p.product_id,
       p.name AS product_name,
       p.price,
       COALESCE(SUM(oi.quantity), 0) AS total_ordered_qty,
       COUNT(oi.order_item_id) AS order_lines_count
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.name, p.price
ORDER BY total_ordered_qty DESC, p.product_id;

-- 2.3. RIGHT JOIN: усі категорії товарів та прив'язані до них позиції (включно з порожніми категоріями)
SELECT p.product_id,
       p.name AS product_name,
       p.price,
       cat.category_id,
       cat.name AS category_name
FROM products p
RIGHT JOIN categories cat ON p.category_id = cat.category_id
ORDER BY cat.category_id, p.product_id;

-- 3. Запити з підзапитами (WHERE, SELECT, HAVING)

-- 3.1. Підзапит у WHERE: товари, ціна яких вища за середню ціну по каталогу
SELECT product_id,
       name,
       price,
       (SELECT ROUND(AVG(price), 2) FROM products) AS catalog_avg_price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- 3.2. Підзапит у SELECT: зведення по клієнтах із підрахунком замовлень та оплаченої суми
SELECT c.customer_id,
       c.full_name,
       c.email,
       (SELECT COUNT(*)
        FROM orders o
        WHERE o.customer_id = c.customer_id) AS orders_count,
       COALESCE((SELECT SUM(p.amount)
                 FROM orders o
                 JOIN payments p ON o.order_id = p.order_id
                 WHERE o.customer_id = c.customer_id
                   AND p.status = 'completed'), 0) AS total_paid
FROM customers c
ORDER BY total_paid DESC;

-- 3.3. Підзапит у HAVING: клієнти, загальна сума покупок яких перевищує середній чек замовлення
SELECT c.customer_id,
       c.full_name,
       SUM(oi.quantity * oi.unit_price) AS customer_total
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(oi.quantity * oi.unit_price) > (
    SELECT AVG(order_sum)
    FROM (
        SELECT SUM(quantity * unit_price) AS order_sum
        FROM order_items
        GROUP BY order_id
    ) AS order_totals
)
ORDER BY customer_total DESC;