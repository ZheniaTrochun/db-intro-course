BEGIN;

SELECT name, price FROM menu_items;

SELECT id, date, status FROM orders
WHERE status = 'New';

INSERT INTO clients (id, name, phone)
VALUES (6, 'Максим', '0506666666');

SELECT * FROM clients WHERE id = 6;

INSERT INTO menu_items (id, name, price)
VALUES (6, 'Кава', 80.00);

SELECT * FROM menu_items WHERE id = 6;

UPDATE clients
SET phone = '0507777777'
WHERE id = 6;

SELECT * FROM clients WHERE id = 6;

UPDATE menu_items
SET price = 90.00
WHERE id = 6;

SELECT * FROM menu_items WHERE id = 6;

DELETE FROM clients WHERE id = 6;

SELECT * FROM clients WHERE id = 6;

DELETE FROM menu_items WHERE id = 6;

SELECT * FROM menu_items WHERE id = 6;

COMMIT;

SELECT COUNT(*) FROM clients;
SELECT COUNT(*) FROM restaurant_tables;
SELECT COUNT(*) FROM menu_items;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;