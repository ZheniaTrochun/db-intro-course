-- Лабораторна робота 4 (OLAP)

-- ===== Агрегація =====

-- 1. Статистика по товарах
SELECT COUNT(*) AS products_count, SUM(stock_qty) AS total_stock,
       AVG(price) AS avg_price, MIN(price) AS min_price, MAX(price) AS max_price
FROM products;

-- 2. Кількість товарів і середня ціна по префектурах
SELECT region_prefecture, COUNT(*) AS products_count, AVG(price) AS avg_price
FROM products
GROUP BY region_prefecture;

-- 3. Префектури, де більше двох товарів
SELECT region_prefecture, COUNT(*) AS products_count
FROM products
GROUP BY region_prefecture
HAVING COUNT(*) > 2;

-- ===== JOIN =====

-- 4. INNER JOIN: замовлення клієнтів
SELECT c.full_name, o.order_date, o.status
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id;

-- 5. LEFT JOIN: клієнти без замовлень
SELECT c.full_name
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 6. RIGHT JOIN: усі товари та їхні оцінки
SELECT p.name, r.rating
FROM reviews AS r
RIGHT JOIN products AS p ON r.product_id = p.product_id;

-- ===== Багатотаблична агрегація =====

-- 7. Кількість відгуків кожного клієнта
SELECT c.full_name, COUNT(r.review_id) AS reviews_count
FROM customers AS c
LEFT JOIN reviews AS r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.full_name;

-- 8. Сума замовлень кожного клієнта без скасованих
SELECT c.full_name, SUM(oi.quantity * oi.unit_price) AS total_ordered
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.customer_id, c.full_name
ORDER BY total_ordered DESC;

-- 9. Типи чаю з виручкою понад 3000
SELECT p.tea_type, SUM(oi.quantity * oi.unit_price) AS revenue
FROM products AS p
JOIN order_items AS oi ON p.product_id = oi.product_id
JOIN orders AS o ON o.order_id = oi.order_id
WHERE o.status <> 'cancelled'
GROUP BY p.tea_type
HAVING SUM(oi.quantity * oi.unit_price) > 3000;

-- ===== Підзапити =====

-- 10. Підзапит у SELECT: відхилення ціни від середньої
SELECT name, price, price - (SELECT AVG(price) FROM products) AS diff
FROM products;

-- 11. Підзапит у WHERE: товари, дорожчі за середню ціну
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- 12. Підзапит з IN: клієнти, які ставили оцінку 5
SELECT full_name
FROM customers
WHERE customer_id IN (SELECT customer_id FROM reviews WHERE rating = 5);

-- 13. Підзапит у HAVING: префектури з середньою ціною нижче загальної
SELECT region_prefecture, AVG(price) AS avg_price
FROM products
GROUP BY region_prefecture
HAVING AVG(price) < (SELECT AVG(price) FROM products);
