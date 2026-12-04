Лабораторна робота №2

Тема: Перетворення ER-діаграми на схему PostgreSQL.

Мета: створення та заповнення таблиць бази даних на основі ER-діаграми першої лабораторної роботи.

1. Створення таблиць

На основі ER-діаграми створено 5 таблиць:

clients — id (PK), name, phone.
restaurant_tables — id (PK), number, capacity.
menu_items — id (PK), name, price.
orders — id (PK), date, status, client_id (FK), table_id (FK).
order_items — id (PK), quantity, unit_price, order_id (FK), menu_item_id (FK).

PK — первинний ключ.
FK — зовнішній ключ.

2. Зв'язки між таблицями

orders.client_id посилається на clients.id.
orders.table_id посилається на restaurant_tables.id.
order_items.order_id посилається на orders.id.
order_items.menu_item_id посилається на menu_items.id.

3. Обмеження

PRIMARY KEY — унікальний ідентифікатор запису.
FOREIGN KEY — забезпечує зв'язок між таблицями.
NOT NULL — обов'язкове значення.
UNIQUE — унікальний номер столика.
CHECK — ціна, кількість та місткість повинні бути більшими за нуль.

4. SQL-скрипти

[create.sql](create.sql) — створення таблиць.
CREATE TABLE clients (
    id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL
);

CREATE TABLE restaurant_tables (
    id INTEGER PRIMARY KEY,
    number INTEGER NOT NULL UNIQUE,
    capacity INTEGER NOT NULL CHECK (capacity > 0)
);

CREATE TABLE menu_items (
    id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price > 0)
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    date DATE NOT NULL,
    status VARCHAR(30) NOT NULL,
    client_id INTEGER NOT NULL REFERENCES clients(id),
    table_id INTEGER NOT NULL REFERENCES restaurant_tables(id)
);

CREATE TABLE order_items (
    id INTEGER PRIMARY KEY,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    order_id INTEGER NOT NULL REFERENCES orders(id),
    menu_item_id INTEGER NOT NULL REFERENCES menu_items(id)
);

[insert.sql](insert.sql) — заповнення таблиць.
INSERT INTO clients (id, name, phone) VALUES
    (1, 'Олександр', '0501111111'),
    (2, 'Андрій', '0502222222'),
    (3, 'Іван', '0503333333'),
    (4, 'Олена', '0504444444'),
    (5, 'Марія', '0505555555');

INSERT INTO restaurant_tables (id, number, capacity) VALUES
    (1, 1, 2),
    (2, 2, 4),
    (3, 3, 4),
    (4, 4, 6),
    (5, 5, 8);

INSERT INTO menu_items (id, name, price) VALUES
    (1, 'Борщ', 120.00),
    (2, 'Піца', 250.00),
    (3, 'Салат', 150.00),
    (4, 'Паста', 200.00),
    (5, 'Чай', 50.00);

INSERT INTO orders (id, date, status, client_id, table_id) VALUES
    (1, '2026-12-01', 'Completed', 1, 1),
    (2, '2026-12-01', 'Completed', 2, 2),
    (3, '2026-12-02', 'Completed', 3, 3),
    (4, '2026-12-03', 'New', 4, 4),
    (5, '2026-12-03', 'New', 5, 5);

INSERT INTO order_items (id, quantity, unit_price, order_id, menu_item_id) VALUES
    (1, 2, 120.00, 1, 1),
    (2, 1, 250.00, 2, 2),
    (3, 2, 150.00, 3, 3),
    (4, 1, 200.00, 4, 4),
    (5, 3, 50.00, 5, 5);

Порядок запуску: спочатку create.sql, потім insert.sql.

5. Заповнення та перевірка

Таблиці створено та заповнено через pgAdmin. У кожну таблицю додано по 5 записів.

Для перевірки використано запити:

SELECT * FROM clients;
SELECT * FROM restaurant_tables;
SELECT * FROM menu_items;
SELECT * FROM orders;
SELECT * FROM order_items;

У кожній таблиці отримано по 5 записів.

Наявність хоча б однієї позиції в кожному замовленні забезпечено тестовими даними.

Висновок: створено реляційну схему бази даних ресторану в PostgreSQL, визначено ключі та обмеження, заповнено таблиці та перевірено їхню роботу.