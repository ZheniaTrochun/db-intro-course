-- ==========================================================
-- Лабораторна робота №5 (Частина 2): Повна схема БД у 3НФ
-- Предметна область: Інтернет-магазин електроніки та гаджетів
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================

DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customer_addresses CASCADE;
DROP TABLE IF EXISTS cities CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- 1. Категорії товарів (3НФ)
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 2. Товари (3НФ)
CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    category_id    INTEGER NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    name           VARCHAR(150) NOT NULL,
    price          NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

-- 3. Покупці (3НФ: атомарні атрибути ПІБ)
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    email       VARCHAR(255) NOT NULL UNIQUE,
    phone       VARCHAR(20) NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. Міста доставки (3НФ: довідник населених пунктів)
CREATE TABLE cities (
    city_id   SERIAL PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL UNIQUE
);

-- 5. Адреси покупців (3НФ: атомарні поля адреси без дублювання)
CREATE TABLE customer_addresses (
    address_id  SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    city_id     INTEGER NOT NULL REFERENCES cities(city_id) ON DELETE RESTRICT,
    street      VARCHAR(150) NOT NULL,
    building    VARCHAR(20) NOT NULL,
    apartment   VARCHAR(20),
    CONSTRAINT uq_customer_address UNIQUE (customer_id, city_id, street, building, apartment)
);

-- 6. Замовлення (3НФ: посилання на нормалізовану адресу через address_id)
CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    address_id  INTEGER NOT NULL REFERENCES customer_addresses(address_id) ON DELETE RESTRICT,
    order_date  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status      VARCHAR(30) NOT NULL DEFAULT 'new'
                CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled'))
);

-- 7. Позиції замовлення (3НФ)
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id    INTEGER NOT NULL REFERENCES products(product_id) ON DELETE RESTRICT,
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id)
);

-- 8. Оплати (3НФ)
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    order_id       INTEGER NOT NULL UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    payment_date   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount         NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(50) NOT NULL
                   CHECK (payment_method IN ('card', 'bank_transfer', 'cash_on_delivery', 'apple_pay', 'google_pay')),
    status         VARCHAR(30) NOT NULL DEFAULT 'pending'
                   CHECK (status IN ('pending', 'completed', 'failed'))
);

-- ==========================================================
-- Заповнення нормалізованої схеми тестовими даними (DML)
-- ==========================================================

INSERT INTO categories (name, description) VALUES
    ('Смартфони', 'Мобільні телефони та флагманські смартфони'),
    ('Ноутбуки', 'Портативні комп''ютери для роботи, навчання та ігор'),
    ('Аудіотехніка', 'Бездротові навушники, гарнітури та акустика'),
    ('Аксесуари', 'Зарядні пристрої, кабелі та захисні чохли');

INSERT INTO products (category_id, name, price, stock_quantity) VALUES
    (1, 'Google Pixel 9 Pro XL', 38999.00, 15),
    (2, 'LENOVO LOQ 14 512GB', 44500.00, 8),
    (3, 'Sony WH-1000XM5', 13499.00, 20),
    (1, 'Samsung Galaxy A37', 9999.00, 50),
    (4, 'Зарядний пристрій USB-C Google 45W', 1199.00, 12);

INSERT INTO customers (last_name, first_name, middle_name, email, phone, created_at) VALUES
    ('Кузьменко', 'Артур', 'Олегович', 'a.kuzmenkoo@example.com', '+380672282282', '2026-10-05 11:20:00'),
    ('Бабенко', 'Ярослав', 'Володимирович', 'y.babenko@example.com', '+380506767676', '2026-10-12 16:40:00'),
    ('Матвіїів', 'Ростислав', 'Степанович', 'r.matviyiv@example.com', '+380632282282', '2026-11-01 09:15:00'),
    ('Резніков', 'Нікіта', 'Сергійович', 'n.reznikov@example.com', '+380936767676', '2026-11-15 19:05:00');

INSERT INTO cities (city_name) VALUES
    ('м. Київ'),
    ('м. Львів'),
    ('м. Одеса');

INSERT INTO customer_addresses (customer_id, city_id, street, building, apartment) VALUES
    (1, 1, 'вул. Хрещатик', '22', '14'),
    (2, 2, 'просп. Свободи', '15', '8'),
    (3, 3, 'вул. Дерибасівська', '10', '8');

INSERT INTO orders (customer_id, address_id, order_date, status) VALUES
    (1, 1, '2026-11-20 10:15:00', 'delivered'),
    (2, 2, '2026-11-22 14:30:00', 'shipped'),
    (1, 1, '2026-11-25 18:45:00', 'paid'),
    (3, 3, '2026-11-27 09:20:00', 'new');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 38999.00),
    (1, 5, 1,  1199.00),
    (2, 2, 1, 44500.00),
    (3, 3, 2, 13499.00),
    (4, 4, 1,  9999.00),
    (4, 5, 2,  1199.00);

INSERT INTO payments (order_id, payment_date, amount, payment_method, status) VALUES
    (1, '2026-11-20 10:16:30', 40198.00, 'card',          'completed'),
    (2, '2026-11-22 14:32:10', 44500.00, 'apple_pay',     'completed'),
    (3, '2026-11-25 18:46:05', 26998.00, 'google_pay',    'completed'),
    (4, '2026-11-27 09:21:00', 12397.00, 'bank_transfer', 'pending');

-- ==========================================================
-- Перевірка цілісності нормалізованої схеми у 3НФ
-- ==========================================================
SELECT o.order_id,
       c.last_name || ' ' || c.first_name AS customer,
       ci.city_name,
       ca.street || ', буд. ' || ca.building || ', кв. ' || COALESCE(ca.apartment, '-') AS full_address,
       o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN customer_addresses ca ON o.address_id = ca.address_id
JOIN cities ci ON ca.city_id = ci.city_id
ORDER BY o.order_id;