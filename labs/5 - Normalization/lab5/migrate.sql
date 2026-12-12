-- Лабораторна робота №5. Нормалізація таблиць магазину пуеру.
-- Перед запуском виконати lab2/puer.sql.

BEGIN;

-- 5.1. Записати кожну смакову ноту окремо й пов’язати її з товарами.
CREATE TABLE flavors (
    flavor_id SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE product_flavors (
    product_id INTEGER REFERENCES products (product_id),
    flavor_id  INTEGER REFERENCES flavors (flavor_id),
    PRIMARY KEY (product_id, flavor_id)
);

INSERT INTO flavors (name)
SELECT DISTINCT t.tag
FROM products AS p
CROSS JOIN UNNEST(p.flavor_tags) AS t(tag)
ORDER BY t.tag;

INSERT INTO product_flavors (product_id, flavor_id)
SELECT DISTINCT p.product_id, f.flavor_id
FROM products AS p
CROSS JOIN UNNEST(p.flavor_tags) AS t(tag)
JOIN flavors AS f ON f.name = t.tag;

ALTER TABLE products DROP COLUMN flavor_tags;

-- 5.2. Винести дані про виробників, регіони та префектури в окремі таблиці.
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

INSERT INTO prefectures (name)
SELECT DISTINCT region_prefecture
FROM products
ORDER BY region_prefecture;

INSERT INTO regions (name, prefecture_id)
SELECT DISTINCT p.producer_region, pf.prefecture_id
FROM products AS p
JOIN prefectures AS pf ON pf.name = p.region_prefecture;

INSERT INTO producers (name, region_id)
SELECT DISTINCT p.producer_name, r.region_id
FROM products AS p
JOIN regions AS r ON r.name = p.producer_region;

ALTER TABLE products ADD COLUMN producer_id INTEGER;

UPDATE products AS p
SET producer_id = pr.producer_id
FROM producers AS pr
WHERE pr.name = p.producer_name;

ALTER TABLE products
    ALTER COLUMN producer_id SET NOT NULL,
    ADD CONSTRAINT products_producer_id_fkey
        FOREIGN KEY (producer_id) REFERENCES producers (producer_id);

ALTER TABLE products
    DROP COLUMN producer_name,
    DROP COLUMN producer_region,
    DROP COLUMN region_prefecture;

-- 5.3. Визначати місто доставки за поштовим індексом.
CREATE TABLE postal_codes (
    postal_code CHAR(5) PRIMARY KEY CHECK (postal_code ~ '^[0-9]{5}$'),
    city        VARCHAR(100) NOT NULL
);

INSERT INTO postal_codes (postal_code, city)
SELECT DISTINCT delivery_postal_code, delivery_city
FROM orders;

ALTER TABLE orders
    ADD CONSTRAINT orders_delivery_postal_code_fkey
        FOREIGN KEY (delivery_postal_code) REFERENCES postal_codes (postal_code),
    DROP CONSTRAINT orders_delivery_postal_code_check,
    DROP COLUMN delivery_city;

COMMIT;
