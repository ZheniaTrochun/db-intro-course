# Лабораторна 3 маніпулювання даними (OLTP)

| № | Мета | Очікуваний і отриманий результат | Успіх |
|---|---|---|---|
| 1 | Шу дешевші за 500 | Товари за зростанням ціни | так |
| 2 | Замовлення з іменами клієнтів | 9 рядків | так |
| 3 | Додати клієнта без телефону | 1 новий рядок, `phone` = NULL | так |
| 4 | Додати відгук | 1 новий відгук клієнта 6 | так |
| 5 | +10% на шени 2021 року, `COMMIT` | 520 → 572, 650 → 715 | так |
| 6 | Змінити ціну і скасувати, `ROLLBACK` | 400 → 100 → знову 400 | так |
| 7 | Видалити відгуки з оцінкою 1 | Видалено 1 рядок | так |

## SQL-скрипт

```sql

-- 0. Перевірка, що таблиці заповнені
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;
SELECT * FROM reviews;
SELECT * FROM suppliers;
SELECT * FROM shipments;
SELECT * FROM shipment_items;

-- 1. Шу пуери, дешевші за 500
SELECT name, price
FROM products
WHERE tea_type = 'shou' AND price < 500
ORDER BY price ASC;

-- 2. Замовлення разом з іменами клієнтів
SELECT c.full_name, o.order_date, o.status
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id;

-- 3. Додавання клієнта без телефону
INSERT INTO customers (full_name, email, registered_at) VALUES
    ('Іван Петренко', 'ivan.p@example.com', '2026-12-08 12:00');

SELECT * FROM customers WHERE email = 'ivan.p@example.com';

-- 4. Додавання відгуку (клієнт 6, товар 7)
INSERT INTO reviews (product_id, customer_id, rating, comment) VALUES
    (7, 6, 4, 'Приємний горіховий смак.');

SELECT * FROM reviews WHERE customer_id = 6;

-- 5. Підняття ціни шенів 2021 року на 10% (у транзакції)
BEGIN;

SELECT name, price FROM products
WHERE tea_type = 'sheng' AND harvest_year = 2021;

UPDATE products
SET price = price * 1.1
WHERE tea_type = 'sheng' AND harvest_year = 2021;

SELECT name, price FROM products
WHERE tea_type = 'sheng' AND harvest_year = 2021;

COMMIT;

-- 6. Демонстрація скасування змін
BEGIN;

UPDATE products
SET price = 100
WHERE product_id = 2;

SELECT name, price FROM products WHERE product_id = 2;

ROLLBACK;

SELECT name, price FROM products WHERE product_id = 2;

-- 7. Видалення відгуків з оцінкою 1
SELECT * FROM reviews WHERE rating = 1;

DELETE FROM reviews
WHERE rating = 1;

SELECT * FROM reviews WHERE rating = 1;
```