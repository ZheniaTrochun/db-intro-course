SELECT COUNT(*) AS total_orders FROM orders;
SELECT AVG(price) AS avg_price, MIN(price) AS min_price, MAX(price) AS max_price FROM menu_items;
SELECT category_name, COUNT(*) AS items_count FROM menu_items GROUP BY category_name;
SELECT item_id, SUM(quantity) AS total_sold
FROM order_items
GROUP BY item_id
HAVING SUM(quantity) > 2;
SELECT o.order_id, c.full_name AS customer_name, e.full_name AS employee_name
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN employees e ON o.employee_id = e.employee_id;
SELECT c.full_name, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;
SELECT m.name, oi.order_id
FROM order_items oi
RIGHT JOIN menu_items m ON oi.item_id = m.item_id;
SELECT c.customer_id, c.full_name, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.full_name;
SELECT name, price
FROM menu_items
WHERE price > (SELECT AVG(price) FROM menu_items);
SELECT c.full_name,
       (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS orders_count
FROM customers c;
SELECT item_id, SUM(quantity) AS total_sold
FROM order_items
GROUP BY item_id
HAVING SUM(quantity) > (SELECT AVG(quantity) FROM order_items);