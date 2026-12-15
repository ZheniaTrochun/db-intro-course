-- 1. Видалення попередніх таблиць із урахуванням залежностей зовнішніх ключів
DROP TABLE IF EXISTS order_items, orders, order_statuses, products, brands, categories, customers CASCADE;

-- 2. Створення таблиць у третій нормальній формі (3НФ)

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(20) NOT NULL
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

-- Нова довідникова таблиця виробників (усуває неатомарність назви та транзитивну залежність у products)
CREATE TABLE brands (
    brand_id SERIAL PRIMARY KEY,
    brand_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    brand_id INTEGER NOT NULL REFERENCES brands(brand_id)
);

-- Нова довідникова таблиця статусів замовлень (усуває дублювання рядків та жорсткий CHECK у orders)
CREATE TABLE order_statuses (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_id INTEGER NOT NULL REFERENCES order_statuses(status_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id)
);

-- Асоціативна таблиця позицій замовлення із закріпленою унікальністю пари (order_id, product_id)
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id)
);

-- 3. Заповнення нормалізованої схеми тестовими даними

INSERT INTO customers (first_name, last_name, email, phone_number) VALUES
('Олександр', 'Коваленко', 'o.kovalenko@example.com', '+380671112233'),
('Марія', 'Шевченко', 'm.shevchenko@example.com', '+380502223344'),
('Дмитро', 'Бондаренко', 'd.bondarenko@example.com', '+380633334455'),
('Анна', 'Ткаченко', 'a.tkachenko@example.com', '+380974445566'),
('Ігор', 'Мельник', 'i.melnyk@example.com', '+380935556677');

INSERT INTO categories (category_name) VALUES
('Ноутбуки та комп''ютери'),
('Смартфони та планшети'),
('Периферія та аксесуари'),
('Монітори'),
('Мережеве обладнання'),
('Комплектуючі ПК');

INSERT INTO brands (brand_name) VALUES
('ASUS'),
('Samsung'),
('Logitech'),
('Dell'),
('TP-Link'),
('Keychron');

INSERT INTO products (name, price, stock_quantity, category_id, brand_id) VALUES
('Ноутбук VivoBook 15', 24999.00, 12, 1, 1),
('Смартфон Galaxy A55', 16499.00, 25, 2, 2),
('Бездротова миша MX Master 3S', 4299.00, 30, 3, 3),
('Монітор 27" IPS QHD', 11500.00, 8, 4, 4),
('Wi-Fi роутер Archer AX55', 2899.00, 18, 5, 5),
('Клавіатура K2', 3799.00, 15, 3, 6);

INSERT INTO order_statuses (status_name) VALUES
('Нове'),
('В обробці'),
('Відправлено'),
('Доставлено'),
('Скасовано');

INSERT INTO orders (order_date, status_id, customer_id) VALUES
('2026-10-14 11:20:00', 4, 1),
('2026-11-03 15:45:00', 4, 2),
('2026-11-20 10:15:00', 3, 1),
('2026-12-01 18:10:00', 2, 3),
('2026-12-05 09:30:00', 5, 4),
('2026-12-08 14:00:00', 1, 2);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 24999.00),
(1, 3, 1, 4299.00),
(2, 2, 1, 16499.00),
(3, 6, 2, 3799.00),
(4, 5, 1, 2899.00),
(5, 4, 1, 11500.00),
(6, 4, 1, 11500.00);

-- 4. Контрольна перевірка цілісності та сумісності з аналітичними запитами (3НФ)
SELECT 
    o.order_id,
    o.order_date,
    os.status_name AS status,
    c.first_name || ' ' || c.last_name AS customer,
    b.brand_name AS brand,
    p.name AS product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM orders o
JOIN order_statuses os ON o.status_id = os.status_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN brands b ON p.brand_id = b.brand_id
ORDER BY o.order_id, p.name;