Лабораторна робота №3

Тема: Маніпулювання даними SQL (OLTP).

Мета: отримання, додавання, оновлення та видалення даних у PostgreSQL.

1. Опис роботи

Для виконання роботи використано базу даних ресторану, створену у другій лабораторній роботі.

Виконано по два основні запити SELECT, INSERT, UPDATE та DELETE.

2. SQL-запити

Файл queries.sql містить наступний код:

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

3. Опис та результати запитів

SELECT 1 — перегляд назв та цін страв. Отримано 5 записів.
SELECT 2 — перегляд замовлень зі статусом New. Отримано 2 записи.
INSERT 1 — додавання нового клієнта. Клієнта Максим успішно додано.
INSERT 2 — додавання нової страви. Каву з ціною 80.00 успішно додано.
UPDATE 1 — зміна телефону клієнта. Номер змінено на 0507777777.
UPDATE 2 — зміна ціни страви. Ціну кави змінено на 90.00.
DELETE 1 — видалення доданого клієнта. Клієнта успішно видалено.
DELETE 2 — видалення доданої страви. Каву успішно видалено.

Отримані результати відповідають очікуваним.

4. Безпека виконання запитів

Для виконання операцій використано транзакцію BEGIN та COMMIT.
У запитах UPDATE та DELETE використано WHERE для зміни та видалення конкретних записів.
Після кожної операції виконано SELECT для перевірки результату.
Під час тестування виникла помилка транзакції 25P02. Для її скасування використано ROLLBACK, після чого операції виконано повторно.

5. Перевірка

Запити протестовано у pgAdmin.

Після виконання операцій перевірено кількість записів у таблицях:

clients — 5 записів.
restaurant_tables — 5 записів.
menu_items — 5 записів.
orders — 5 записів.
order_items — 5 записів.

Початкові дані другої лабораторної роботи залишилися без змін.

Порядок запуску: запустити queries.sql у базі даних restaurant, створеній у другій лабораторній роботі.

Висновок: отримано навички використання SQL-запитів SELECT, INSERT, UPDATE та DELETE. 
Перевірено їх роботу у PostgreSQL.