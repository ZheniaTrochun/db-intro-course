SELECT COUNT(*) AS total_orders
FROM orders;

SELECT AVG(price) AS avg_price,
       MIN(price) AS min_price,
       MAX(price) AS max_price
FROM menu_items;

SELECT status, COUNT(*) AS total
FROM orders
GROUP BY status
ORDER BY status;

SELECT status, COUNT(*) AS total
FROM orders
GROUP BY status
HAVING COUNT(*) > 1;

SELECT orders.id, clients.name, orders.status
FROM orders
INNER JOIN clients ON orders.client_id = clients.id;

SELECT clients.name, COUNT(orders.id) AS total
FROM clients
LEFT JOIN orders ON clients.id = orders.client_id
GROUP BY clients.id, clients.name;

SELECT menu_items.name,
       SUM(order_items.quantity * order_items.unit_price) AS total
FROM order_items
RIGHT JOIN menu_items ON order_items.menu_item_id = menu_items.id
GROUP BY menu_items.id, menu_items.name;

SELECT name, price
FROM menu_items
WHERE price > (SELECT AVG(price) FROM menu_items);

SELECT name
FROM clients
WHERE id IN (
    SELECT client_id FROM orders
    WHERE status = 'New'
);

SELECT name, price
FROM menu_items
WHERE price = (SELECT MAX(price) FROM menu_items);