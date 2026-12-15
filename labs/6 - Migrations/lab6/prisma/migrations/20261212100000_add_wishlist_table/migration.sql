-- Додати таблицю обраних товарів клієнта
CREATE TABLE wishlist_items (
    customer_id INTEGER REFERENCES customers (customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
    product_id  INTEGER REFERENCES products (product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    added_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id, product_id)
);
