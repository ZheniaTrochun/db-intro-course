-- ==========================================================
-- Лабораторна робота №5 (Частина 1): Міграція схеми до 3НФ
-- Виконав: Кузьменко Артур, група ІМ-55
-- ==========================================================

-- 1. Приведення таблиці customers до 1НФ (розділення складеного атрибута full_name)
ALTER TABLE customers
    ADD COLUMN last_name   VARCHAR(50),
    ADD COLUMN first_name  VARCHAR(50),
    ADD COLUMN middle_name VARCHAR(50);

UPDATE customers
SET last_name   = SPLIT_PART(full_name, ' ', 1),
    first_name  = SPLIT_PART(full_name, ' ', 2),
    middle_name = NULLIF(SPLIT_PART(full_name, ' ', 3), '');

ALTER TABLE customers
    ALTER COLUMN last_name SET NOT NULL,
    ALTER COLUMN first_name SET NOT NULL,
    DROP COLUMN full_name;

-- 2. Створення довідника міст (3НФ: усунення транзитивної залежності та дублювання назв міст)
CREATE TABLE cities (
    city_id   SERIAL PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO cities (city_name)
SELECT DISTINCT SPLIT_PART(shipping_address, ', ', 1)
FROM orders;

-- 3. Декомпозиція адрес доставки у таблицю customer_addresses (1НФ + 2НФ + 3НФ)
CREATE TABLE customer_addresses (
    address_id  SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    city_id     INTEGER NOT NULL REFERENCES cities(city_id) ON DELETE RESTRICT,
    street      VARCHAR(150) NOT NULL,
    building    VARCHAR(20) NOT NULL,
    apartment   VARCHAR(20),
    CONSTRAINT uq_customer_address UNIQUE (customer_id, city_id, street, building, apartment)
);

INSERT INTO customer_addresses (customer_id, city_id, street, building, apartment)
SELECT DISTINCT
    o.customer_id,
    c.city_id,
    SPLIT_PART(o.shipping_address, ', ', 2),
    SPLIT_PART(o.shipping_address, ', ', 3),
    NULLIF(REPLACE(SPLIT_PART(o.shipping_address, ', ', 4), 'кв. ', ''), '')
FROM orders o
JOIN cities c ON c.city_name = SPLIT_PART(o.shipping_address, ', ', 1);

-- 4. Оновлення таблиці orders: заміна неатомарного shipping_address на зовнішній ключ address_id
ALTER TABLE orders
    ADD COLUMN address_id INTEGER REFERENCES customer_addresses(address_id) ON DELETE RESTRICT;

UPDATE orders o
SET address_id = ca.address_id
FROM customer_addresses ca
JOIN cities c ON ca.city_id = c.city_id
WHERE o.customer_id = ca.customer_id
  AND SPLIT_PART(o.shipping_address, ', ', 1) = c.city_name
  AND SPLIT_PART(o.shipping_address, ', ', 2) = ca.street
  AND SPLIT_PART(o.shipping_address, ', ', 3) = ca.building;

ALTER TABLE orders
    ALTER COLUMN address_id SET NOT NULL,
    DROP COLUMN shipping_address;