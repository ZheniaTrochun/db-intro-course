-- Лабораторна 2. Фізична схема інтернет-книгарні «Літера».
-- Схема навмисно містить надлишкові стовпці (позначені DENORM).
-- Їх прибирає лабораторна 5.

DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO postgres;
GRANT ALL ON SCHEMA public TO public;

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name        VARCHAR(80)  NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE authors (
    author_id  SERIAL PRIMARY KEY,
    full_name  VARCHAR(120) NOT NULL,
    birth_year INTEGER CHECK (birth_year BETWEEN 1000 AND 2100),
    country    VARCHAR(80)  NOT NULL
);

CREATE TABLE books (
    book_id          SERIAL PRIMARY KEY,
    isbn             VARCHAR(13)  NOT NULL UNIQUE CHECK (isbn ~ '^[0-9]{13}$'),
    title            VARCHAR(200) NOT NULL,
    category_id      INTEGER      NOT NULL REFERENCES categories (category_id),
    -- DENORM: category_id -> category_name, порушення 3НФ
    category_name    VARCHAR(80)  NOT NULL,
    publication_year INTEGER      NOT NULL CHECK (publication_year BETWEEN 1400 AND 2100),
    price            NUMERIC(8,2) NOT NULL CHECK (price > 0),
    stock_qty        INTEGER      NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    page_count       INTEGER      NOT NULL CHECK (page_count > 0),
    warehouse_code   VARCHAR(10)  NOT NULL,
    -- DENORM: неатомарний список авторів, порушення 1НФ
    author_list      TEXT         NOT NULL
);

CREATE TABLE book_authors (
    book_id   INTEGER NOT NULL REFERENCES books (book_id),
    author_id INTEGER NOT NULL REFERENCES authors (author_id),
    PRIMARY KEY (book_id, author_id)
);

CREATE TABLE promotions (
    promotion_id     SERIAL PRIMARY KEY,
    name             VARCHAR(120) NOT NULL,
    book_id          INTEGER REFERENCES books (book_id),
    discount_percent NUMERIC(5,2) NOT NULL
        CHECK (discount_percent >= 0 AND discount_percent <= 100)
);

CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(160) NOT NULL UNIQUE
        CHECK (position('@' IN email) > 1),
    phone         VARCHAR(20),
    city_name     VARCHAR(80) NOT NULL,
    region_name   VARCHAR(80) NOT NULL,
    country_iso   CHAR(2)     NOT NULL,
    -- DENORM: country_iso -> country_name, порушення 3НФ
    country_name  VARCHAR(80) NOT NULL,
    registered_at DATE        NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE orders (
    order_id       SERIAL PRIMARY KEY,
    customer_id    INTEGER      NOT NULL REFERENCES customers (customer_id),
    -- DENORM: customer_id -> customer_name, customer_email, порушення 3НФ
    customer_name  VARCHAR(120) NOT NULL,
    customer_email VARCHAR(160) NOT NULL,
    ordered_at     TIMESTAMP    NOT NULL DEFAULT NOW(),
    status         VARCHAR(20)  NOT NULL DEFAULT 'new'
        CHECK (status IN ('new', 'paid', 'shipped', 'cancelled')),
    -- Факт замовлення, а не копія міста клієнта: адреса доставки може відрізнятись.
    shipping_city  VARCHAR(80)  NOT NULL
);

CREATE TABLE order_items (
    order_id   INTEGER      NOT NULL REFERENCES orders (order_id),
    book_id    INTEGER      NOT NULL REFERENCES books (book_id),
    quantity   INTEGER      NOT NULL CHECK (quantity > 0),
    -- Знімок ціни на момент покупки: залежить від повного ключа (order_id, book_id).
    unit_price NUMERIC(8,2) NOT NULL CHECK (unit_price > 0),
    -- DENORM: book_id -> book_title, часткова залежність, порушення 2НФ
    book_title VARCHAR(200) NOT NULL,
    PRIMARY KEY (order_id, book_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id   INTEGER        NOT NULL UNIQUE REFERENCES orders (order_id),
    amount     NUMERIC(10,2)  NOT NULL CHECK (amount > 0),
    method     VARCHAR(20)    NOT NULL CHECK (method IN ('card', 'cash', 'invoice')),
    paid_at    TIMESTAMP      NOT NULL DEFAULT NOW()
);

COMMENT ON COLUMN books.category_name IS
    'Денормалізація: дубль categories.name (порушення 3НФ).';
COMMENT ON COLUMN books.author_list IS
    'Денормалізація: неатомарний список авторів (порушення 1НФ).';
COMMENT ON COLUMN customers.country_name IS
    'Денормалізація: визначається country_iso (порушення 3НФ).';
COMMENT ON COLUMN orders.customer_name IS
    'Денормалізація: визначається customer_id (порушення 3НФ).';
COMMENT ON COLUMN orders.customer_email IS
    'Денормалізація: визначається customer_id (порушення 3НФ).';
COMMENT ON COLUMN order_items.book_title IS
    'Денормалізація: залежить лише від book_id (порушення 2НФ).';
COMMENT ON COLUMN order_items.unit_price IS
    'Знімок ціни на момент покупки. Залежить від повного ключа позиції.';
