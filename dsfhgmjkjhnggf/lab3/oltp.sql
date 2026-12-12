-- Лабораторна 3. OLTP-операції книгарні «Літера».
-- Запускати на свіжих даних лабораторної 2 (scripts/reset_lab2.sh).
-- Кожен UPDATE і DELETE обмежений умовою WHERE.

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM orders WHERE order_id = 9 AND status = 'cancelled'
    ) OR EXISTS (
        SELECT 1 FROM customers WHERE customer_id = 9
    ) THEN
        RAISE EXCEPTION
            'Скрипт OLTP треба запускати на свіжих даних lab 2';
    END IF;
END $$;

-- SELECT. Книги дешевші за 300 грн, які ще є на складі.
SELECT title, price, stock_qty
FROM books
WHERE price < 300 AND stock_qty > 0
ORDER BY price, title;

-- SELECT. Замовлення конкретного клієнта.
SELECT order_id, ordered_at, status, shipping_city
FROM orders
WHERE customer_email = 'olena.koval@example.com'
ORDER BY ordered_at;

-- SELECT з JOIN. Склад замовлення №1 до змін.
SELECT b.title, oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS line_total
FROM order_items oi
JOIN books b ON b.book_id = oi.book_id
WHERE oi.order_id = 1
ORDER BY b.title;

-- INSERT. Новий клієнт.
INSERT INTO customers (
    customer_id, full_name, email, phone,
    city_name, region_name, country_iso, country_name, registered_at
) VALUES (
    9, 'Тарас Гриценко', 'taras.hrytsenko@example.com', '+380671110000',
    'Київ', 'Київська', 'UA', 'Україна', '2025-12-01'
);

-- INSERT. Нове замовлення і позиція. Ціна фіксується в позиції.
INSERT INTO orders (
    order_id, customer_id, customer_name, customer_email,
    ordered_at, status, shipping_city
) VALUES (
    13, 9, 'Тарас Гриценко', 'taras.hrytsenko@example.com',
    '2025-12-01 10:00', 'new', 'Київ'
);

INSERT INTO order_items (order_id, book_id, quantity, unit_price, book_title)
VALUES (13, 11, 1, 180.00, 'Тореадори з Васюківки');

-- UPDATE. Списати одну книгу зі складу і позначити замовлення оплаченим.
UPDATE books
SET stock_qty = stock_qty - 1
WHERE book_id = 11 AND stock_qty >= 1;

UPDATE orders
SET status = 'paid'
WHERE order_id = 13 AND status = 'new';

-- INSERT. Оплата щойно створеного замовлення.
INSERT INTO payments (order_id, amount, method, paid_at)
VALUES (13, 180.00, 'card', '2025-12-01 10:05');

-- UPDATE. Зміна телефону одного клієнта.
UPDATE customers
SET phone = '+380501110000'
WHERE customer_id = 1;

-- Перевірка вставлених і змінених рядків.
SELECT customer_id, full_name, phone
FROM customers
WHERE customer_id IN (1, 9)
ORDER BY customer_id;

SELECT book_id, title, stock_qty
FROM books
WHERE book_id = 11;

SELECT o.order_id, o.status, p.amount, p.method
FROM orders o
JOIN payments p ON p.order_id = o.order_id
WHERE o.order_id = 13;

-- SELECT перед видаленням: скасоване замовлення №9 і його позиція.
SELECT o.order_id, o.status, oi.book_id, oi.book_title
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_id = 9;

-- DELETE. Спочатку позиції, потім саме замовлення. WHERE не дає зачепити інші рядки.
DELETE FROM order_items
WHERE order_id = 9;

DELETE FROM orders
WHERE order_id = 9 AND status = 'cancelled';

-- Перевірка: замовлення №9 зникло, решта на місці.
SELECT COUNT(*) AS order_9_left FROM orders WHERE order_id = 9;
SELECT COUNT(*) AS orders_left FROM orders;

-- Обмеження CHECK відхиляє від'ємну ціну. Дані не змінюються.
DO $$
BEGIN
    UPDATE books SET price = -1 WHERE book_id = 1;
    RAISE EXCEPTION 'CHECK (price > 0) не спрацював';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'CHECK спрацював: %', SQLERRM;
END $$;

-- Обмеження FOREIGN KEY відхиляє замовлення неіснуючого клієнта.
DO $$
BEGIN
    INSERT INTO orders (order_id, customer_id, customer_name, customer_email, shipping_city)
    VALUES (999, 999, 'Ніхто', 'none@example.com', 'Київ');
    RAISE EXCEPTION 'FOREIGN KEY не спрацював';
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'FK спрацював: %', SQLERRM;
END $$;

SELECT setval('customers_customer_id_seq', (SELECT MAX(customer_id) FROM customers));
SELECT setval('orders_order_id_seq', (SELECT MAX(order_id) FROM orders));
SELECT setval('payments_payment_id_seq', (SELECT MAX(payment_id) FROM payments));
