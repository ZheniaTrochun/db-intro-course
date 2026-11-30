-- Lab 4: auto parts shop. Read-only queries.

-- A1 - Number of products
SELECT COUNT(*) AS total_products FROM products;

-- A2 - Price statistics
SELECT ROUND(AVG(price), 2) AS avg_price, MIN(price) AS min_price, MAX(price) AS max_price FROM products;

-- A3 - Successful payments
SELECT SUM(amount) AS successful_payment_total FROM payments WHERE status = 'successful';

-- A4 - Orders by status
SELECT status, COUNT(*) AS order_count FROM orders GROUP BY status ORDER BY status;

-- A5 - Average price by category
SELECT c.name AS category, ROUND(AVG(p.price), 2) AS avg_price
FROM categories c JOIN products p ON p.category_id = c.category_id
GROUP BY c.category_id, c.name ORDER BY c.category_id;

-- A6 - Customers with multiple orders
SELECT customer_id, COUNT(*) AS order_count FROM orders
GROUP BY customer_id HAVING COUNT(*) > 1 ORDER BY customer_id;
