-- Лабораторна 5. Перетворення схеми лабораторної 2 на 3НФ без втрати фактів.
-- Запускати на свіжих даних lab2-ddl, один раз.

BEGIN;

CREATE TABLE countries (
    country_iso  CHAR(2) PRIMARY KEY,
    country_name VARCHAR(80) NOT NULL UNIQUE
);

INSERT INTO countries (country_iso, country_name)
SELECT DISTINCT country_iso, country_name
FROM customers;

CREATE TABLE cities (
    city_id     SERIAL PRIMARY KEY,
    city_name   VARCHAR(80) NOT NULL,
    region_name VARCHAR(80) NOT NULL,
    country_iso CHAR(2)     NOT NULL REFERENCES countries (country_iso),
    UNIQUE (country_iso, city_name)
);

INSERT INTO cities (city_name, region_name, country_iso)
SELECT DISTINCT city_name, region_name, country_iso
FROM customers
ORDER BY country_iso, city_name;

ALTER TABLE customers ADD COLUMN city_id INTEGER;

UPDATE customers AS cu
SET city_id = ci.city_id
FROM cities AS ci
WHERE cu.city_name = ci.city_name
  AND cu.region_name = ci.region_name
  AND cu.country_iso = ci.country_iso;

ALTER TABLE customers ALTER COLUMN city_id SET NOT NULL;
ALTER TABLE customers DROP COLUMN city_name;
ALTER TABLE customers DROP COLUMN region_name;
ALTER TABLE customers DROP COLUMN country_iso;
ALTER TABLE customers DROP COLUMN country_name;
ALTER TABLE customers
    ADD CONSTRAINT customers_city_id_fkey
    FOREIGN KEY (city_id) REFERENCES cities (city_id);

-- 1НФ: список авторів уже є в book_authors, текстовий дубль прибираємо.
ALTER TABLE books DROP COLUMN author_list;

-- 3НФ: назва категорії зберігається лише в categories.
ALTER TABLE books DROP COLUMN category_name;

-- 3НФ: ім'я та пошта клієнта визначаються customer_id і живуть у customers.
ALTER TABLE orders DROP COLUMN customer_name;
ALTER TABLE orders DROP COLUMN customer_email;

-- 2НФ: назва книги залежить лише від book_id і живе в books.
-- unit_price не чіпаємо: це ціна саме цієї позиції замовлення.
ALTER TABLE order_items DROP COLUMN book_title;

COMMIT;
