-- БЛОК 1. SELECT отримання та фільтрація даних

-- Запит 1.1: Отримати список товарів дорожчих за 10 000 грн із зазначенням їх залишку на складі
SELECT product_id, name, price, stock_quantity
FROM products
WHERE price > 10000.00
ORDER BY price DESC;

-- Запит 1.2: Отримати всі замовлення конкретної клієнтки (customer_id = 1) або зі статусом 'Нове'
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 1 OR status = 'Нове';

-- Запит 1.3: Отримати деталі замовлення №1 із назвами товарів та підрахунком вартості кожної позиції (JOIN)
SELECT
    oi.order_item_id,
    oi.order_id,
    p.name AS product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS subtotal
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
WHERE oi.order_id = 1;

-- БЛОК 2. INSERT додавання нових записів

-- Запит 2.1: Реєстрація нового клієнта
INSERT INTO customers (first_name, last_name, email, phone_number)
VALUES ('Софія', 'Лисенко', 's.lysenko@example.com', '+380667778899');

-- Перевірка вставки нового клієнта
SELECT customer_id, first_name, last_name, email, phone_number
FROM customers
WHERE email = 's.lysenko@example.com';
 
-- Запит 2.2: Додавання нового товару в категорію №3 ("Периферія та аксесуари")
INSERT INTO products (name, price, stock_quantity, category_id)
VALUES ('Механічна клавіатура Keychron K2', 5499.00, 15, 3);

-- Перевірка вставки нового товару
SELECT product_id, name, price, stock_quantity, category_id
FROM products
WHERE name = 'Механічна клавіатура Keychron K2';

-- Запит 2.3: Оформлення нового замовлення для клієнтки Софії Лисенко (customer_id = 6)
INSERT INTO orders (order_date, status, customer_id)
VALUES ('2026-11-28 15:20:00', 'Нове', 6);

-- Перевірка створеного замовлення
SELECT order_id, order_date, status, customer_id
FROM orders
WHERE customer_id = 6;

-- Запит 2.4: Додавання двох позицій товарів у нове замовлення (order_id = 6)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES
    (6, 6, 1, 5499.00),
    (6, 3, 1, 4299.00);

-- Перевірка позицій замовлення №6
SELECT order_item_id, order_id, product_id, quantity, unit_price
FROM order_items
WHERE order_id = 6;

-- БЛОК 3. UPDATE безпечне оновлення існуючих записів

-- Запит 3.1: Перевірка поточного стану замовлення №4 перед оновленням
SELECT order_id, status, customer_id
FROM orders
WHERE order_id = 4;

-- Оновлення статусу замовлення №4 з 'Нове' на 'В обробці'
UPDATE orders
SET status = 'В обробці'
WHERE order_id = 4;

-- Перевірка результату оновлення
SELECT order_id, status, customer_id
FROM orders
WHERE order_id = 4;

-- Запит 3.2: Списання проданого товару зі складу та оновлення ціни для товару product_id = 6
SELECT product_id, name, price, stock_quantity
FROM products
WHERE product_id = 6;

UPDATE products
SET stock_quantity = stock_quantity - 1,
    price = 5299.00
WHERE product_id = 6;

-- Перевірка оновленого залишку та ціни
SELECT product_id, name, price, stock_quantity
FROM products
WHERE product_id = 6;

-- Запит 3.3: Оновлення контактного телефону клієнта (customer_id = 3)
UPDATE customers
SET phone_number = '+380639990011'
WHERE customer_id = 3;

SELECT customer_id, first_name, last_name, phone_number
FROM customers
WHERE customer_id = 3;


-- БЛОК 4. DELETE безпечне видалення записів із попередньою перевіркою


-- Запит 4.1: Попередній SELECT перед видаленням помилкової позиції (order_item_id = 8) із замовлення №6
SELECT order_item_id, order_id, product_id, quantity, unit_price
FROM order_items
WHERE order_item_id = 8;

-- Видалення конкретної позиції замовлення за первинним ключем
DELETE FROM order_items
WHERE order_item_id = 8;

-- Перевірка, що рядок видалено, а інші позиції замовлення №6 залишилися
SELECT order_item_id, order_id, product_id, quantity, unit_price
FROM order_items
WHERE order_id = 6;

-- БЛОК 5. Фінальна перевірка цілісності та кількості записів у всіх таблицях

SELECT * FROM customers ORDER BY customer_id;
SELECT * FROM categories ORDER BY category_id;
SELECT * FROM products ORDER BY product_id;
SELECT * FROM orders ORDER BY order_id;
SELECT * FROM order_items ORDER BY order_item_id;