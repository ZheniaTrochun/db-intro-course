DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    job_title VARCHAR(50) NOT NULL
);
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE
);
CREATE TABLE menu_items (
    item_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC(8,2) NOT NULL CHECK (price > 0),
    category_id INTEGER NOT NULL,
    category_name VARCHAR(50) NOT NULL
);
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'paid', 'cancelled')),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id)
);
CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    item_id INTEGER NOT NULL REFERENCES menu_items(item_id),
    item_name VARCHAR(100) NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(8,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, item_id)
);
INSERT INTO employees (full_name, job_title) VALUES
    ('Оксана Мельник', 'бариста'),
    ('Андрій Коваль', 'бариста'),
    ('Ірина Шевчук', 'касир'),
    ('Петро Бондар', 'менеджер');
INSERT INTO customers (full_name, phone) VALUES
    ('Іван Петренко', '+380501110001'),
    ('Марія Ткачук', '+380501110002'),
    ('Олег Савчук', '+380501110003'),
    ('Наталія Дяченко', '+380501110004'),
    ('Ольга Гончар', '+380501110005');
INSERT INTO menu_items (name, price, category_id, category_name) VALUES
    ('Еспресо', 45.00, 1, 'Кава'),
    ('Лате', 70.00, 1, 'Кава'),
    ('Капучино', 65.00, 1, 'Кава'),
    ('Чорний чай', 40.00, 2, 'Чай'),
    ('Чізкейк', 85.00, 3, 'Десерти'),
    ('Круасан', 55.00, 3, 'Десерти');
INSERT INTO orders (order_date, status, customer_id, employee_id) VALUES
    ('2026-11-02 09:15:00', 'paid', 1, 1),
    ('2026-11-02 10:40:00', 'paid', 2, 1),
    ('2026-11-03 12:05:00', 'paid', 1, 2),
    ('2026-11-03 14:30:00', 'new', 3, 3),
    ('2026-11-04 08:50:00', 'cancelled', 4, 2);
INSERT INTO order_items (order_id, item_id, item_name, quantity, unit_price) VALUES
    (1, 1, 'Еспресо', 2, 45.00),
    (1, 5, 'Чізкейк', 1, 85.00),
    (2, 2, 'Лате', 1, 70.00),
    (3, 1, 'Еспресо', 1, 45.00),
    (3, 3, 'Капучино', 2, 65.00),
    (3, 5, 'Чізкейк', 1, 85.00),
    (4, 4, 'Чорний чай', 2, 40.00),
    (5, 2, 'Лате', 1, 70.00),
    (5, 4, 'Чорний чай', 1, 40.00);
SELECT * FROM employees;
SELECT * FROM customers;
SELECT * FROM menu_items;
SELECT * FROM orders;
SELECT * FROM order_items;