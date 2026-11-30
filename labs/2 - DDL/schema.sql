-- ==========================================================
-- Лабораторна робота №2: Схема БД "Інтернет-магазин"
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
-- 1. Категорії товарів
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);
-- 2. Товари (зв'язок 1:N з categories)
CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    category_id    INTEGER NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    name           VARCHAR(150) NOT NULL,
    price          NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);
-- 3. Покупці
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    email       VARCHAR(255) NOT NULL UNIQUE,
    phone       VARCHAR(20) NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
-- 4. Замовлення (зв'язок 1:N з customers)
CREATE TABLE orders (
    order_id         SERIAL PRIMARY KEY,
    customer_id      INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    order_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status           VARCHAR(30) NOT NULL DEFAULT 'new'
                     CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled')),
    shipping_address TEXT NOT NULL
);
-- 5. Позиції замовлення (зв'язок M:N між orders та products)
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id    INTEGER NOT NULL REFERENCES products(product_id) ON DELETE RESTRICT,
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id)
);
-- 6. Оплати (зв'язок 1:1 з orders забезпечується через UNIQUE на order_id)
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
-- Заповнення таблиць тестовими даними (DML)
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

INSERT INTO customers (full_name, email, phone, created_at) VALUES
    ('Кузьменко Артур Олегович', 'a.kuzmenkoo@example.com', '+380672282282', '2026-10-05 11:20:00'),
    ('Бабенко Ярослав Володимирович', 'y.babenko@example.com', '+380506767676', '2026-10-12 16:40:00'),
    ('Матвіїів Ростислав Степанович', 'r.matviyiv@example.com', '+380632282282', '2026-11-01 09:15:00'),
    ('Резніков Нікіта Сергійович', 'n.reznikov@example.com', '+380936767676', '2026-11-15 19:05:00');

INSERT INTO orders (customer_id, order_date, status, shipping_address) VALUES
    (1, '2026-11-20 10:15:00', 'delivered', 'м. Київ, вул. Хрещатик, 22, кв. 14'),
    (2, '2026-11-22 14:30:00', 'shipped',   'м. Львів, просп. Свободи, 15, кв. 8'),
    (1, '2026-11-25 18:45:00', 'paid',      'м. Київ, вул. Хрещатик, 22, кв. 14'),
    (3, '2026-11-27 09:20:00', 'new',       'м. Одеса, вул. Дерибасівська, 10, кв. 8');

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
-- Перевірка заповнених даних
-- ==========================================================
SELECT * FROM categories;
SELECT * FROM products;
SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;