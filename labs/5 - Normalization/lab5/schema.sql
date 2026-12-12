-- 1. Створити таблиці та встановити зв’язки між ними.
DROP TABLE IF EXISTS shipment_items, shipments, suppliers, reviews, payments,
    order_items, orders, postal_codes, product_flavors, flavors, products,
    producers, regions, prefectures, customers CASCADE;

CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    phone         VARCHAR(20),
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE prefectures (
    prefecture_id SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE regions (
    region_id     SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    prefecture_id INTEGER NOT NULL REFERENCES prefectures (prefecture_id)
);

CREATE TABLE producers (
    producer_id SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    region_id   INTEGER NOT NULL REFERENCES regions (region_id)
);

CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    sku          VARCHAR(20) NOT NULL UNIQUE,
    name         VARCHAR(100) NOT NULL,
    tea_type     VARCHAR(10) NOT NULL CHECK (tea_type IN ('sheng', 'shou')),
    form         VARCHAR(10) NOT NULL CHECK (form IN ('bing', 'tuo', 'zhuan', 'loose')),
    harvest_year INTEGER NOT NULL CHECK (harvest_year BETWEEN 1950 AND 2100),
    weight_g     INTEGER NOT NULL CHECK (weight_g > 0),
    price        NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_qty    INTEGER NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    producer_id  INTEGER NOT NULL REFERENCES producers (producer_id)
);

CREATE TABLE flavors (
    flavor_id SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE product_flavors (
    product_id INTEGER REFERENCES products (product_id),
    flavor_id  INTEGER REFERENCES flavors (flavor_id),
    PRIMARY KEY (product_id, flavor_id)
);

CREATE TABLE postal_codes (
    postal_code CHAR(5) PRIMARY KEY CHECK (postal_code ~ '^[0-9]{5}$'),
    city        VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    order_id             SERIAL PRIMARY KEY,
    customer_id          INTEGER NOT NULL REFERENCES customers (customer_id),
    order_date           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status               VARCHAR(20) NOT NULL DEFAULT 'new'
                         CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled')),
    delivery_street      VARCHAR(150) NOT NULL,
    delivery_postal_code CHAR(5) NOT NULL REFERENCES postal_codes (postal_code)
);

CREATE TABLE order_items (
    order_id     INTEGER REFERENCES orders (order_id),
    product_id   INTEGER REFERENCES products (product_id),
    product_name VARCHAR(100) NOT NULL,
    quantity     INTEGER NOT NULL CHECK (quantity > 0),
    unit_price   NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id   INTEGER NOT NULL UNIQUE REFERENCES orders (order_id),
    amount     NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    method     VARCHAR(20) NOT NULL CHECK (method IN ('card', 'cash_on_delivery', 'bank_transfer')),
    status     VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'refunded')),
    paid_at    TIMESTAMP
);

CREATE TABLE reviews (
    review_id   SERIAL PRIMARY KEY,
    product_id  INTEGER NOT NULL REFERENCES products (product_id),
    customer_id INTEGER NOT NULL REFERENCES customers (customer_id),
    rating      INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (product_id, customer_id)
);

CREATE TABLE suppliers (
    supplier_id   SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    city          VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100) NOT NULL
);

CREATE TABLE shipments (
    shipment_id     SERIAL PRIMARY KEY,
    supplier_id     INTEGER NOT NULL REFERENCES suppliers (supplier_id),
    shipped_date    DATE NOT NULL,
    arrival_date    DATE,
    received_date   DATE,
    customs_status  VARCHAR(20) NOT NULL CHECK (customs_status IN ('in_transit', 'at_customs', 'cleared')),
    tracking_number VARCHAR(30) NOT NULL UNIQUE,
    shipping_cost   NUMERIC(10, 2) NOT NULL CHECK (shipping_cost >= 0),
    CHECK (arrival_date >= shipped_date),
    CHECK (received_date >= arrival_date)
);

CREATE TABLE shipment_items (
    shipment_id INTEGER REFERENCES shipments (shipment_id),
    product_id  INTEGER REFERENCES products (product_id),
    quantity    INTEGER NOT NULL CHECK (quantity > 0),
    unit_cost   NUMERIC(10, 2) NOT NULL CHECK (unit_cost > 0),
    PRIMARY KEY (shipment_id, product_id)
);

-- 2 Заповнити довідники для товарів і замовлень.
INSERT INTO prefectures (name) VALUES
    ('Сішуанбаньна'), ('Пуер'), ('Ліньцан');

INSERT INTO regions (name, prefecture_id)
SELECT v.region, pf.prefecture_id
FROM (VALUES ('Іу', 'Сішуанбаньна'), ('Менхай', 'Сішуанбаньна'), ('Цзінмай', 'Пуер'),
             ('Менку', 'Ліньцан'), ('Улян', 'Пуер')) AS v(region, prefecture)
JOIN prefectures AS pf ON pf.name = v.prefecture;

INSERT INTO producers (name, region_id)
SELECT v.producer, r.region_id
FROM (VALUES ('Yiwu Tea Works', 'Іу'), ('Menghai Tea Works', 'Менхай'),
             ('Jingmai Tea Works', 'Цзінмай'), ('Lincang Tea Works', 'Менку'),
             ('Wuliang Tea Works', 'Улян')) AS v(producer, region)
JOIN regions AS r ON r.name = v.region;

INSERT INTO flavors (name) VALUES
    ('медовий'), ('квітковий'), ('землистий'), ('горіховий'), ('фруктовий'),
    ('деревний'), ('камфорний'), ('какао'), ('трав’яний');

INSERT INTO postal_codes (postal_code, city) VALUES
    ('01001', 'Київ'), ('02000', 'Київ'), ('03056', 'Київ'), ('03134', 'Київ'),
    ('23100', 'Жмеринка'), ('45000', 'Ковель');

-- 3 Додати клієнтів, товари та смакові ноти кожного чаю.
INSERT INTO customers (full_name, email, phone, registered_at) VALUES
    ('Олександр Оксюк',   'oleksandr.o@example.com', '+3800000001', '2026-01-14 10:20'),
    ('Володимир Потужний', 'volodymyr@example.com',    '+3800000002', '2026-03-02 14:05'),
    ('Артем Романюк',     'artem.r@example.com',     NULL,          '2026-05-19 09:40'),
    ('Артем Прокопюк',    'artem.p@example.com',     '+3800000004', '2026-07-08 18:30'),
    ('Олександр Баняк',   'oleksandr.b@example.com', '+3800000005', '2026-08-23 12:15'),
    ('Остап Бігудь',      'ostap@example.com',       NULL,          '2026-10-11 16:50');

INSERT INTO products (sku, name, tea_type, form, harvest_year, weight_g, price, stock_qty, producer_id)
SELECT v.sku, v.name, v.tea_type, v.form, v.harvest_year, v.weight_g, v.price, v.stock_qty, pr.producer_id
FROM (VALUES
    ('PU-001', 'Шен Іу',       'sheng', 'bing',  2021, 200, 520, 18, 'Yiwu Tea Works'),
    ('PU-002', 'Шу Менхай',    'shou',  'bing',  2022, 200, 400, 30, 'Menghai Tea Works'),
    ('PU-003', 'Шен Цзінмай',  'sheng', 'tuo',   2020, 150, 750, 9,  'Jingmai Tea Works'),
    ('PU-004', 'Шу Булан',     'shou',  'zhuan', 2019, 250, 600, 15, 'Menghai Tea Works'),
    ('PU-005', 'Шу Ліньцан',   'shou',  'loose', 2023, 100, 420, 21, 'Lincang Tea Works'),
    ('PU-006', 'Шен Менку',    'sheng', 'bing',  2021, 200, 650, 11, 'Lincang Tea Works'),
    ('PU-007', 'Шу Іу',        'shou',  'tuo',   2024, 100, 320, 25, 'Yiwu Tea Works'),
    ('PU-008', 'Шен Улян',     'sheng', 'bing',  2023, 200, 540, 10, 'Wuliang Tea Works')
) AS v(sku, name, tea_type, form, harvest_year, weight_g, price, stock_qty, producer_name)
JOIN producers AS pr ON pr.name = v.producer_name
ORDER BY v.sku;

INSERT INTO product_flavors (product_id, flavor_id)
SELECT p.product_id, f.flavor_id
FROM (VALUES
    ('PU-001', 'медовий'),   ('PU-001', 'квітковий'),
    ('PU-002', 'землистий'), ('PU-002', 'горіховий'),
    ('PU-003', 'медовий'),   ('PU-003', 'фруктовий'),
    ('PU-004', 'деревний'),  ('PU-004', 'камфорний'),
    ('PU-005', 'какао'),     ('PU-005', 'землистий'),
    ('PU-006', 'фруктовий'), ('PU-006', 'трав’яний'),
    ('PU-007', 'горіховий'), ('PU-007', 'какао'),
    ('PU-008', 'квітковий'), ('PU-008', 'трав’яний')
) AS v(sku, flavor)
JOIN products AS p ON p.sku = v.sku
JOIN flavors AS f ON f.name = v.flavor;

-- 4 Додати замовлення, оплати й відгуки.
INSERT INTO orders (customer_id, order_date, status, delivery_street, delivery_postal_code) VALUES
    (1, '2026-11-03 10:00', 'delivered', 'вул. Борщагівська, 144', '03056'),
    (2, '2026-11-05 11:00', 'delivered', 'вул. Олекси Тихого, 8',  '03134'),
    (3, '2026-11-07 12:00', 'delivered', 'вул. Ковельська, 15',    '45000'),
    (5, '2026-11-18 15:00', 'new',       'вул. Леніна, 3',         '02000'),
    (4, '2026-11-09 09:00', 'cancelled', 'вул. Перемоги, 10',      '23100'),
    (1, '2026-11-12 14:00', 'delivered', 'вул. Борщагівська, 144', '03056'),
    (2, '2026-11-15 10:00', 'shipped',   'вул. Олекси Тихого, 8',  '03134'),
    (5, '2026-11-20 16:00', 'new',       'вул. Леніна, 3',         '02000'),
    (3, '2026-11-22 10:00', 'paid',      'вул. Незалежності, 21',  '01001');

INSERT INTO order_items (order_id, product_id, product_name, quantity, unit_price) VALUES
    (1, 1, 'Шен Іу', 2, 500), (1, 2, 'Шу Менхай', 1, 400),
    (2, 3, 'Шен Цзінмай', 2, 750),
    (3, 2, 'Шу Менхай', 1, 400), (3, 4, 'Шу Булан', 1, 600),
    (4, 1, 'Шен Іу', 1, 520),
    (5, 3, 'Шен Цзінмай', 1, 750),
    (6, 5, 'Шу Ліньцан', 2, 420),
    (7, 4, 'Шу Булан', 1, 600), (7, 6, 'Шен Менку', 1, 650),
    (8, 8, 'Шен Улян', 1, 540),
    (9, 5, 'Шу Ліньцан', 1, 420), (9, 7, 'Шу Іу', 2, 320);

INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES
    (1, 1400, 'card',             'completed', '2026-11-03 10:05'),
    (2, 1500, 'bank_transfer',    'completed', '2026-11-06 10:00'),
    (3, 1000, 'card',             'completed', '2026-11-07 12:10'),
    (4, 520,  'cash_on_delivery', 'pending',   NULL),
    (5, 750,  'card',             'refunded',  '2026-11-09 09:04'),
    (6, 840,  'card',             'completed', '2026-11-12 14:10'),
    (7, 1250, 'bank_transfer',    'completed', '2026-11-16 11:00'),
    (9, 1060, 'card',             'completed', '2026-11-22 10:04');

INSERT INTO reviews (product_id, customer_id, rating, comment, created_at) VALUES
    (1, 1, 5, 'Розслабляє.', '2026-11-14 19:00'),
    (3, 2, 5, 'Дуже смачний! В голову дало!', '2026-11-10 18:00'),
    (2, 3, 4, 'Нормальний чай, за свої гроші непоганий.', '2026-11-12 20:00'),
    (4, 3, 1, 'Не сподобався, на запах як корова.', '2026-11-13 18:00'),
    (5, 1, 5, 'не сподобалось. В упаковці знайшов мертвого щура', '2026-11-20 17:00'),
    (4, 2, 5, 'Смак м’який, буду брати ще.', '2026-11-25 13:00');

-- 5.5. Додати постачальників і партії чаю.
INSERT INTO suppliers (name, city, contact_email) VALUES
    ('Yunnan Tea Export',        'Куньмін', 'yunnan@example.com'),
    ('Лінь Хуань Інтертеймент',  'Менхай',  'linhuan@example.com'),
    ('Lincang Tea Partners',     'Ліньцан', 'lincang@example.com'),
    ('Ким чен ін логістік',      'Дандун',  'kim@example.com'),
    ('Jinghong Tea Logistics',   'Цзінхун', 'jinghong@example.com');

INSERT INTO shipments (supplier_id, shipped_date, arrival_date, received_date,
                       customs_status, tracking_number, shipping_cost) VALUES
    (1, '2025-11-29', '2025-12-19', '2025-12-22', 'cleared',    'CN-UA-001', 900),
    (2, '2025-12-14', '2026-01-04', '2026-01-06', 'cleared',    'CN-UA-002', 1250),
    (3, '2026-02-09', '2026-03-01', '2026-03-02', 'cleared',    'CN-UA-003', 1100),
    (4, '2026-02-26', '2026-03-17', '2026-03-19', 'cleared',    'CN-UA-004', 960),
    (5, '2026-03-07', '2026-03-26', NULL,         'at_customs', 'CN-UA-005', 1050),
    (1, '2026-03-20', NULL,         NULL,         'in_transit', 'CN-UA-006', 980);

INSERT INTO shipment_items (shipment_id, product_id, quantity, unit_cost) VALUES
    (1, 1, 21, 280), (1, 2, 32, 210), (1, 3, 11, 460),
    (2, 4, 17, 340), (2, 7, 27, 190),
    (3, 5, 24, 215), (3, 6, 12, 350),
    (4, 8, 11, 290),
    (5, 1, 10, 275), (5, 4, 8, 350),
    (6, 3, 6, 440), (6, 8, 9, 280);
