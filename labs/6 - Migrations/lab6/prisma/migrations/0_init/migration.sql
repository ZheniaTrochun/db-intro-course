-- 1. Створити таблиці за схемою з минулої лабораторної роботи.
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
