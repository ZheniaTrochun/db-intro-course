-- Lab 4: auto parts shop. Read-only queries.

-- S1 - Products priced above the catalog average (WHERE)
SELECT product_id, name, price FROM products
WHERE price > (SELECT AVG(price) FROM products) ORDER BY price DESC, product_id;

-- S2 - Order count per customer (SELECT)
SELECT c.customer_id, c.first_name,
       (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS order_count
FROM customers c ORDER BY c.customer_id;

-- S3 - Categories above the catalog average (HAVING)
SELECT c.name AS category, ROUND(AVG(p.price), 2) AS avg_price
FROM categories c JOIN products p ON p.category_id = c.category_id
GROUP BY c.category_id, c.name
HAVING AVG(p.price) > (SELECT AVG(price) FROM products) ORDER BY c.category_id;
